/// Model for feature showcase items
/// Contains information about each app feature to be displayed in the carousel
class FeatureShowcase {
  final String title;
  final String description;
  final String iconAsset;
  final List<String>? bulletPoints;

  const FeatureShowcase({
    required this.title,
    required this.description,
    required this.iconAsset,
    this.bulletPoints,
  });

  /// Static list of all app features to showcase
  static const List<FeatureShowcase> allFeatures = [
    FeatureShowcase(
      title: 'Collage Creator',
      description: 'Turn your memories into beautiful collages! Pick your best photos and create stunning visual stories – perfect for sharing or',
      iconAsset: 'assets/images/featuredpic1.png',
    ),
    FeatureShowcase(
      title: 'GIF Maker',
      description: 'Express your emotions with custom GIFs! Create fun, animated moments from your videos or photos in just a few taps.',
      iconAsset: 'assets/images/featuredpic2.png',
    ),
    FeatureShowcase(
      title: 'Make Your Own Invitation',
      description: 'Design beautiful, personalized invites for weddings, birthdays, baby showers, and more. Choose a theme, add your event details, and send it instantly!',
      iconAsset: 'assets/images/featuredpic1.png',
    ),
    FeatureShowcase(
      title: 'Family Tree',
      description: 'Never forget a loved one\'s special day again! Create a visual family tree, add Birthdays and anniversaries, and let Nyota remind you and help send cards or wishes on time.',
      iconAsset: 'assets/images/featuredpic3.png',
    ),
    FeatureShowcase(
      title: 'Nyota Diary',
      description: 'Planning a wedding or big event? Nyota Diary helps you:',
      iconAsset: 'assets/images/featuredpic4.png',
      bulletPoints: [
        'Create and manage your guest list',
        'Track gifts or money received from each guest',
        'Get real-time statistics to stay organized and grateful'
      ],
    ),
  ];

  /// Get features count
  static int get featuresCount => allFeatures.length;

  /// Get feature by index
  static FeatureShowcase getFeatureAt(int index) {
    if (index < 0 || index >= allFeatures.length) {
      return allFeatures.first;
    }
    return allFeatures[index];
  }
}