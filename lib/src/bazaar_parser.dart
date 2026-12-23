import 'package:universal_html/html.dart';

import 'bazaar_model.dart';

/// Tibia.com bazaar DOM scraping, kept out of the plain data models in
/// `bazaar_model.dart` so markup/selector changes only touch this file.
///
/// Import it through `package:forgottenlandapp_models/bazaar_parser.dart`;
/// the `models.dart` barrel does not export it. The legacy
/// `Bazaar.fromListDivElement` / `Auction.fromDivElement` constructors
/// delegate here for now: once the ETL (the only scraping caller) imports
/// this entry point instead, those constructors and the `universal_html`
/// dependency can be removed from the models package.
Bazaar parseBazaarCards(List<dynamic> list) {
  final List<Auction> auctions = <Auction>[];
  for (dynamic e in list) {
    if (e is DivElement) {
      try {
        auctions.add(parseAuctionCard(e));
      } catch (_) {
        // Skip a malformed auction card so one bad card does not
        // take down the whole bazaar list.
      }
    }
  }
  auctions.sort((Auction a, Auction b) => (b.level ?? 0).compareTo(a.level ?? 0));
  return Bazaar(auctions: auctions);
}

/// Parses one Tibia.com auction card element. Throws [FormatException]
/// when the card has no character name or auction link.
Auction parseAuctionCard(dynamic card) {
  if (card is! DivElement) {
    throw FormatException(
      'Malformed auction card: missing character name or auction link.',
    );
  }
  final DivElement divE = card;
  final Auction auction = Auction();
  // Prefer the dedicated name element; the text split is only a fallback.
  // A fixed child-index path for the link broke silently (every card
  // skipped, empty bazaar) whenever Tibia.com tweaked the card markup,
  // so find the auction link by its href instead.
  auction.name = divE.querySelector('.AuctionCharacterName a')?.text?.trim() ?? divE.text?.split('Level:').firstOrNull?.trim();
  final List<String>? pipeParts = divE.text?.split('|');
  auction.sex = pipeParts != null && pipeParts.length > 2 ? pipeParts[2].trim() : null;
  auction.world?.name = divE.text?.split('World:').lastOrNull?.split('Auction Start:').firstOrNull?.trim() ?? '';
  auction.level = int.tryParse(divE.text?.split('Level:').lastOrNull?.split('|').firstOrNull?.trim() ?? '');
  auction.minimumBid = int.tryParse(
    divE.text?.split('Minimum Bid:').lastOrNull?.split('My Bid Limit').firstOrNull?.replaceAll(',', '').trim() ?? '',
  );
  auction.currentBid = int.tryParse(
    divE.text?.split('Current Bid:').lastOrNull?.split('My Bid Limit').firstOrNull?.replaceAll(',', '').trim() ?? '',
  );
  auction.url = divE.querySelectorAll('a').map((Element a) => a.attributes['href']).whereType<String>().where((String href) => href.contains('auctionid=')).firstOrNull;
  if (auction.name == null || auction.name!.isEmpty || auction.url == null) {
    throw FormatException(
      'Malformed auction card: missing character name or auction link.',
    );
  }
  return auction;
}
