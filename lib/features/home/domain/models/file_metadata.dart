class FileMetadata {
  final String key;
  final String name;
  final int? size; // bytes, null for folders
  final String? lastModified;
  final bool isFolder;
  final String fileType; // "folder", "pdf", "compressed", "image", "video", "document", "other"

  FileMetadata({
    required this.key,
    required this.name,
    this.size,
    this.lastModified,
    required this.isFolder,
    required this.fileType,
  });

  factory FileMetadata.fromJson(Map<String, dynamic> json) {
    return FileMetadata(
      key: json['key'] as String,
      name: json['name'] as String,
      size: json['size'] as int?,
      lastModified: json['lastModified'] as String?,
      isFolder: json['isFolder'] as bool? ?? json['folder'] as bool,
      fileType: json['fileType'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'key': key,
      'name': name,
      'size': size,
      'lastModified': lastModified,
      'isFolder': isFolder,
      'fileType': fileType,
    };
  }
}
