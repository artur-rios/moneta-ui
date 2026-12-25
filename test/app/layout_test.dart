import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moneta_ui/app/layout.dart';

void main() {
  test('given a phone width, when classified, then compact', () {
    expect(WindowSize.of(390), WindowSize.compact);
  });

  test('given a tablet width, when classified, then medium', () {
    expect(WindowSize.of(600), WindowSize.medium);
    expect(WindowSize.of(839), WindowSize.medium);
  });

  test('given a desktop width, when classified, then expanded', () {
    expect(WindowSize.of(840), WindowSize.expanded);
  });

  test('given each window size, when mapped, then Bifrost lays it out in the same class', () {
    expect(WindowSize.compact.windowClass, BifrostWindowClass.compact);
    expect(WindowSize.medium.windowClass, BifrostWindowClass.medium);
    expect(WindowSize.expanded.windowClass, BifrostWindowClass.expanded);
  });
}
