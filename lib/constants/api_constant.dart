class ApiAuth {
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  static const String register = '$baseUrl/register';
  static const String login = '$baseUrl/login';
  static const String logout = '$baseUrl/logout';
  static const String user = '$baseUrl/user';

}

class ApiConstant {
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  static const String missions = '$baseUrl/missions';
  static const String clippedNews = '$baseUrl/clipped-news';
}

class ApiEksternal {
  static const String baseUrl = 'https://api.spaceflightnewsapi.net/v4/articles';
  static const String postsEndpoint = '/news';
}

