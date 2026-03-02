class AppConfig {
  // Base prefix for all file operations - never work at bucket root
  // This is a business rule: all files must be stored under test/
  // Base prefix is now dynamic based on user ID
  // static const String basePrefix = 'test/'; //*
  
  // API endpoint
  static const String apiBaseUrl = 'http://192.168.0.22:8081/api/files';
  static const String actionsApiBaseUrl = 'http://192.168.0.22:8082/api/file-actions';
  static const String authApiBaseUrl = 'http://192.168.0.22:8081/api/auth'; //*
}
