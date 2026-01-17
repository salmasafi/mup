class ApiEndpoints {
  // Base URL
  static const String baseUrl = 'https://dev.portal.mavoid.com/api/v2';

  // Auth
  static const String login = '$baseUrl/auth/login';

  // Ticket
  static const String tickets = '$baseUrl/tickets';

  // Employee
  static const String employees = '$baseUrl/employees';

  // Department
  static const String departments = '$baseUrl/departments';

  // Notifications
  static const String notifications = '$baseUrl/notifications';
  static const String notificationsCount = '$baseUrl/notifications/count';
  static const String notificationsReadAll = '$baseUrl/notifications/read-all';
  static String notificationRead(String id) =>
      '$baseUrl/notifications/$id/read';

  // WebSocket
  static const String notificationsWebSocket = 'https://dev.portal.mavoid.com';
}
