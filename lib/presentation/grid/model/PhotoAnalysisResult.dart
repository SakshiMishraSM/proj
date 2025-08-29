class PhotoAnalysisResult {
  double faceScore = 0.0;
  double colorScore = 0.0;
  double compositionScore = 0.0;
  double brightnessScore = 0.0;
  double contrastScore = 0.0;
  double sharpnessScore = 0.0;
  double transformationScore = 0.0;
  double totalScore = 0.0;
  
  String getDetailedAnalysis() {
    return 'Face: ${(faceScore * 100).round()}%, '
           'Color: ${(colorScore * 100).round()}%, '
           'Composition: ${(compositionScore * 100).round()}%, '
           'Brightness: ${(brightnessScore * 100).round()}%, '
           'Contrast: ${(contrastScore * 100).round()}%, '
           'Sharpness: ${(sharpnessScore * 100).round()}%';
  }
}


class PhotoRanking {
  final int photoIndex;
  final double score;
  final PhotoAnalysisResult analysis;
  
  PhotoRanking({
    required this.photoIndex,
    required this.score,
    required this.analysis,
  });
}
