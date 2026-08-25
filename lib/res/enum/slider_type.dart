enum SliderType { lottie, gif, image, custom }

SliderType mapStringToSliderType(String? type) {
  switch (type) {
    case 'image':
      return SliderType.image;
    case 'gif':
      return SliderType.gif;
    case 'lottie':
      return SliderType.lottie;
    case 'custom':
      return SliderType.custom;
    default:
      return SliderType.custom;
  }
}
