class YtThumbnail {
  final String url;
  final int? width;
  final int? height;

  const YtThumbnail({required this.url, this.width, this.height});

  Map<String, dynamic> toJson() =>
      {'url': url, 'width': width, 'height': height};
}
