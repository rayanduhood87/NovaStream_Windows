import 'package:flutter_test/flutter_test.dart';
import 'package:another_iptv_player/novastream/offline.dart';

void main() {
  test('direct file extensions accepted, segmented streams rejected', () {
    expect(directVideoExtension('https://example.com/movie/42.mp4', null), 'mp4');
    expect(directVideoExtension('https://example.com/movie/42.MKV?a=1', null), 'mkv');
    expect(directVideoExtension('https://example.com/movie/42', 'mp4'), 'mp4');
    expect(directVideoExtension('https://example.com/movie/42.m3u8', 'mp4'), isNull);
    expect(directVideoExtension('file:///etc/test.mp4', null), isNull);
    expect(directVideoExtension('invalid', 'mkv'), isNull);
  });
  test('download filenames must not escape the library', () {
    expect(safeDownloadName('A/B:C?'), 'A_B_C_');
    expect(safeDownloadName('    '), 'Video');
    expect(safeDownloadName('Film...'), 'Film');
    expect(safeDownloadName(List.filled(200, 'A').join()).length, 95);
  });
}
