class AboutPage {
  final int id;
  final String titleRu;
  final String textRu;
  final String titleTk;
  final String textTk;

  AboutPage({
    required this.id,
    required this.titleRu,
    required this.textRu,
    required this.titleTk,
    required this.textTk,
  });

  String titleFor(String lang) => lang == 'tk' && titleTk.isNotEmpty ? titleTk : titleRu;
  String textFor(String lang) => lang == 'tk' && textTk.isNotEmpty ? textTk : textRu;

  factory AboutPage.fromJson(Map<String, dynamic> json) => AboutPage(
        id: json['id'],
        titleRu: json['title_ru'] ?? '',
        textRu: json['text_ru'] ?? '',
        titleTk: json['title_tk'] ?? '',
        textTk: json['text_tk'] ?? '',
      );
}
