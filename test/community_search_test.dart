import 'package:flutter_test/flutter_test.dart';
import 'package:musify/utilities/community_search.dart';

void main() {
  test('splits a title and artist in either order', () {
    expect(communitySearchTerms('Голі дівчата - DZIDZIO'), [
      'Голі',
      'дівчата',
      'DZIDZIO',
    ]);
    expect(communitySearchTerms('DZIDZIO Гопа-гопа'), [
      'DZIDZIO',
      'Гопа',
      'гопа',
    ]);
  });
  test('removes filter syntax and limits abusive queries', () {
    expect(communitySearchTerms('a,or.(owner_id.eq.*) %_'), [
      'a',
      'or',
      'owner',
      'id',
      'eq',
    ]);
    expect(communitySearchTerms('  ()  '), isEmpty);
    expect(communitySearchTerms(List.filled(20, 'song').join(' ')).length, 8);
    expect(communitySearchTerms('x' * 100).single.length, 80);
  });
}
