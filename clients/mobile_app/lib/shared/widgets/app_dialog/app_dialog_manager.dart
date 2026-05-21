import 'package:flutter/material.dart';
import 'package:badmintion_championship/core/engine_dialog/app_snackbar_engine.dart';

/// AppDialogManager handles displaying error/success dialogs and snackbars
class AppDialogManager {
  static void error(String message, {BuildContext? context}) {
    if (context != null) {
      AppSnackbarEngine.showError(context, message: message);
    }
  }

  static void success(String message, {BuildContext? context}) {
    if (context != null) {
      AppSnackbarEngine.showSuccess(context, message: message);
    }
  }

  static void info(String message, {BuildContext? context}) {
    if (context != null) {
      AppSnackbarEngine.showInfo(context, message: message);
    }
  }

  static void warning(String message, {BuildContext? context}) {
    if (context != null) {
      AppSnackbarEngine.showWarning(context, message: message);
    }
  }
}
