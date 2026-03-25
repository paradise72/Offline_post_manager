import 'package:intl/intl.dart';
import 'package:flutter/material.dart';

class UIHelper {
  static String formatDateTime(DateTime dt, {bool showTime = true}) {
    if (showTime) {
      return DateFormat('dd MMM yyyy, HH:mm').format(dt);
    }
    return DateFormat('dd MMM yyyy').format(dt);
  }

  static String truncate(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength).trim()}...';
  }

  static String getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  static void showSnackBar(
    BuildContext context,
    String message, {
    bool isError = false,
    Duration duration = const Duration(seconds: 3),
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade400 : Colors.green.shade400,
        behavior: SnackBarBehavior.floating,
        duration: duration,
        margin: const EdgeInsets.all(12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}

class ValidationHelper {
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? validateMinLength(String? value, int min, String fieldName) {
    if (value == null || value.trim().length < min) {
      return '$fieldName must be at least $min characters';
    }
    return null;
  }

  static String? validateMaxLength(String? value, int max, String fieldName) {
    if (value != null && value.trim().length > max) {
      return '$fieldName must be less than $max characters';
    }
    return null;
  }
}

class DBHelper {
  static int? toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  static DateTime parseDateTime(String isoString, {DateTime? fallback}) {
    try {
      return DateTime.parse(isoString);
    } catch (_) {
      return fallback ?? DateTime.now();
    }
  }
}

class AppConstants {
  static const String dbName = 'offline_posts.db';
  static const int dbVersion = 1;
  static const String tableName = 'posts';
  
  static const String fieldId = 'id';
  static const String fieldTitle = 'title';
  static const String fieldContent = 'content';
  static const String fieldAuthor = 'author';
  static const String fieldCreatedAt = 'createdAt';
  static const String fieldUpdatedAt = 'updatedAt';
}