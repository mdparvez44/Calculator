import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Weight List Data Persistence Across Real Process Restarts', () async {
    const projectDir = '/home/md/Desktop/App/Calculator_app';
    const childTestPath = 'test/list_screen_save_test.dart';

    final res = await Process.run(
      'flutter',
      [
        'test',
        childTestPath,
        '--plain-name',
        'Persistence across service reinitialization retains stored records under list_screen_machine_records_v2 key'
      ],
      workingDirectory: projectDir,
    );

    expect(res.exitCode, 0);
  });
}
