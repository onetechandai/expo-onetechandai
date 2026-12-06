class AppAssets {
  AppAssets._();

  static const String _svg = 'assets/svg';
  static const String _img = 'assets/images';

  static const String logo = '$_img/logo.png';
  static const String molecule = '$_svg/molecule.svg';
  static const String swoosh = '$_svg/swoosh.svg';
  static const String swooshPlain = '$_svg/swoosh_plain.svg';
  static const String echo = '$_svg/echo.svg';
  static String station(int index) =>
      '$_svg/stations/${((index % 8) + 1).toString().padLeft(2, '0')}.svg';
}
