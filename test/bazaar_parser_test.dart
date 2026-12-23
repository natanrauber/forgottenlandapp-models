import 'package:forgottenlandapp_models/bazaar_parser.dart';
import 'package:forgottenlandapp_models/models.dart';
import 'package:test/test.dart';
import 'package:universal_html/parsing.dart';

String _card(String name, int level, int id) => '''
<div class="Auction">
  <div class="AuctionCharacterName"><a href="https://www.tibia.com/charactertrade/?subtopic=currentcharactertrades&amp;auctionid=$id">$name</a></div>
  <div>Level: $level | Vocation: Knight | male | World: Antica
  Auction Start: Dec 20 2026, 10:00 CET
  Minimum Bid: 1,000 My Bid Limit: 5,000
  Current Bid: 2,500 My Bid Limit: 5,000</div>
</div>''';

void main() {
  final List<dynamic> cards = parseHtmlDocument('''
    ${_card('Low Level', 50, 111)}
    <div class="Auction"><div>No auction link here</div></div>
    ${_card('High Level', 200, 222)}
  ''').querySelectorAll('div.Auction').toList();

  test('parses cards, skips malformed, sorts by level descending', () {
    final Bazaar bazaar = parseBazaarCards(<dynamic>[...cards, 'not an element']);
    expect(bazaar.auctions, hasLength(2));
    expect(bazaar.auctions.first.name, 'High Level');
    expect(bazaar.auctions.first.level, 200);
    expect(bazaar.auctions.first.sex, 'male');
    expect(bazaar.auctions.first.world?.name, 'Antica');
    expect(bazaar.auctions.first.minimumBid, 1000);
    expect(bazaar.auctions.first.currentBid, 2500);
    expect(bazaar.auctions.first.url, contains('auctionid=222'));
    expect(bazaar.auctions.last.name, 'Low Level');
  });

  test('legacy constructors delegate to the parser', () {
    final Bazaar bazaar = Bazaar.fromListDivElement(cards);
    expect(bazaar.auctions.map((Auction a) => a.name), <String>['High Level', 'Low Level']);
    expect(Auction.fromDivElement(cards.first).name, 'Low Level');
    expect(() => Auction.fromDivElement(cards[1]), throwsFormatException);
  });

  test('fromJson/toJson wire format unchanged', () {
    final Bazaar bazaar = parseBazaarCards(cards);
    final Map<String, dynamic> json = bazaar.toJson();
    expect(Bazaar.fromJson(json).toJson(), json);
  });
}
