class EcoMapsConfig {
  static const String baseUrl = 'https://voice.kernelforge.codes';
  static const String map3dUrl = '$baseUrl/map3d';
  static const String styleUrl = '$baseUrl/tiles/style.json';
  static const String routingBase = '$baseUrl/route/v1/driving';
  static const String defaultCountry = 'cameroon';

  static String routeUrl(double lng1, double lat1, double lng2, double lat2, {String country = defaultCountry}) =>
      '$routingBase/$lng1,$lat1;$lng2,$lat2?country=$country&overview=full&geometries=geojson&steps=true';
}
