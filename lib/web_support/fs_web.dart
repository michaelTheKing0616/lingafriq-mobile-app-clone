/// Web build: there is no file system, so the Hive folder never "exists".
class File {
  File(this.path);
  final String path;
  Future<int> length() async => 0;
}

class Directory {
  Directory(this.path);
  final String path;
  Future<bool> exists() async => false;
  Stream<File> list({bool recursive = false}) => const Stream<File>.empty();
}
