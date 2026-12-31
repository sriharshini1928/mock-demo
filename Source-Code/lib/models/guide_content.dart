class GuideArticle {
  const GuideArticle({
    required this.id,
    required this.category,
    required this.title,
    required this.summary,
    required this.steps,
  });

  final String id;
  final String category;
  final String title;
  final String summary;
  final List<String> steps;
}

class FaqItem {
  const FaqItem({
    required this.question,
    required this.answer,
  });

  final String question;
  final String answer;
}
