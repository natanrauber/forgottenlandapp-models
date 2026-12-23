import 'package:forgottenlandapp_utils/utils.dart';

import '../models.dart';
import 'bazaar_parser.dart';

class Bazaar {
  Bazaar({
    this.auctions = const <Auction>[],
  });

  /// Legacy scraping constructor, delegating to `bazaar_parser.dart`.
  /// Prefer `parseBazaarCards` from
  /// `package:forgottenlandapp_models/bazaar_parser.dart`; this
  /// constructor goes away once the ETL imports that entry point.
  Bazaar.fromListDivElement(List<dynamic> list) {
    auctions = parseBazaarCards(list).auctions;
  }

  Bazaar.fromJson(Map<String, dynamic> json) {
    json.clean();
    if (json['auctions'] is List<dynamic>) {
      for (dynamic e in json['auctions'] as List<dynamic>) {
        if (e is Map<String, dynamic>) auctions.add(Auction.fromJson(e));
      }
    }
  }

  List<Auction> auctions = <Auction>[];

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = <String, dynamic>{};
    json['auctions'] = auctions.map((Auction e) => e.toJson()).toList();
    return json.clean();
  }
}

class Auction {
  Auction();

  /// Legacy scraping constructor, delegating to `bazaar_parser.dart`.
  /// Prefer `parseAuctionCard` from
  /// `package:forgottenlandapp_models/bazaar_parser.dart`; this
  /// constructor goes away once the ETL imports that entry point.
  Auction.fromDivElement(dynamic divE) {
    final Auction parsed = parseAuctionCard(divE);
    name = parsed.name;
    sex = parsed.sex;
    world = parsed.world;
    level = parsed.level;
    minimumBid = parsed.minimumBid;
    currentBid = parsed.currentBid;
    url = parsed.url;
  }

  Auction.fromJson(Map<String, dynamic> json) {
    json.clean();
    if (json['name'] is String) name = json['name'] as String;
    if (json['sex'] is String) sex = json['sex'] as String;
    if (json['world'] is Map<String, dynamic>) world = World.fromJson(json['world'] as Map<String, dynamic>);
    if (json['level'] is int) level = json['level'] as int;
    if (json['minimum_bid'] is int) minimumBid = json['minimum_bid'] as int;
    if (json['current_bid'] is int) currentBid = json['current_bid'] as int;
    if (json['url'] is String) url = json['url'] as String;
  }

  String? name;
  String? sex;
  World? world = World();
  int? level;
  int? minimumBid;
  int? currentBid;
  String? url;

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = <String, dynamic>{};
    json['name'] = name;
    json['sex'] = sex;
    json['world'] = world?.toJson();
    json['level'] = level;
    json['minimum_bid'] = minimumBid;
    json['current_bid'] = currentBid;
    json['url'] = url;
    return json.clean();
  }
}
