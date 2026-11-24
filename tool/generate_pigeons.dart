import 'dart:io';

void main() async {
  stdout.writeln('Generating Pigeon files...');

  final pigeonFiles = Directory('pigeons').listSync().where((file) => file.path.endsWith('.dart'));

  for (final file in pigeonFiles) {
    stdout.writeln('Processing ${file.path}...');
    final result = await Process.run('dart', [
      'run',
      'pigeon',
      '--input',
      file.path,
    ]);

    if (result.exitCode != 0) {
      stdout.writeln('Error generating Pigeon for ${file.path}:');
      stdout.writeln(result.stdout);
      stdout.writeln(result.stderr);
      exit(1);
    }
  }

  final generatedDir = Directory('lib/generated');
  if (generatedDir.existsSync()) {
    await Process.run('dart', [
      'format',
      'lib/generated/.',
    ]);
  }

  stdout.writeln('Generation complete.');
}
