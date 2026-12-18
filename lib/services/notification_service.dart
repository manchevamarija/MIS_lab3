import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

tz.TZDateTime nextNoon(tz.TZDateTime now) {
  final day = now.hour < 12 ? now.day : now.day + 1;
  return tz.TZDateTime(now.location, now.year, now.month, day, 12);
}

class NotificationService extends ChangeNotifier {
  static const _dailyId = 1;
  static const _title = 'Рецепт на денот';
  static const _body = 'Те чека нов рецепт за денес.';
  static const _channel = AndroidNotificationChannel(
    'daily_recipe',
    'Рецепт на денот',
    importance: Importance.high,
  );
  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'daily_recipe',
      'Рецепт на денот',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  final _local = FlutterLocalNotificationsPlugin();
  final _subscriptions = <StreamSubscription>[];
  FirebaseMessaging? _messaging;
  bool enabled = false;
  bool ready = false;

  bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> initialize(VoidCallback openRecipe) async {
    if (!supported) return;
    tz.initializeTimeZones();
    await _local.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_recipe'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (_) => openRecipe(),
    );
    final launch = await _local.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) openRecipe();

    if (defaultTargetPlatform == TargetPlatform.android) {
      await _android?.createNotificationChannel(_channel);
      await _configureFirebase(openRecipe);
    }
    final pending = await _local.pendingNotificationRequests();
    enabled = pending.any((request) => request.id == _dailyId);
    ready = true;
    notifyListeners();
    if (enabled) {
      await _schedule();
      unawaited(_register());
    }
  }

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _local.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  Future<void> _configureFirebase(VoidCallback openRecipe) async {
    try {
      await Firebase.initializeApp();
      _messaging = FirebaseMessaging.instance;
      _subscriptions.add(
        _messaging!.onRegistered.listen((_) {
          if (kDebugMode) debugPrint('Firebase Messaging registered');
        }),
      );
      _subscriptions.add(
        FirebaseMessaging.onMessage.listen((message) {
          if (enabled) {
            unawaited(
              showNow(title: message.notification?.title, body: message.notification?.body),
            );
          }
        }),
      );
      _subscriptions.add(FirebaseMessaging.onMessageOpenedApp.listen((_) => openRecipe()));
      if (await _messaging!.getInitialMessage() != null) openRecipe();
    } catch (error) {
      debugPrint('Firebase Messaging is unavailable: $error');
    }
  }

  Future<void> _register() async {
    try {
      await _messaging?.register();
    } catch (error) {
      // A network failure must not prevent the offline daily reminder.
      debugPrint('FCM registration failed: $error');
    }
  }

  Future<bool> _requestPermission() async {
    if (_messaging != null) {
      final settings = await _messaging!.requestPermission();
      return settings.authorizationStatus == AuthorizationStatus.authorized;
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return await _android?.requestNotificationsPermission() ?? false;
    }
    return await _local
            .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(alert: true, sound: true) ??
        false;
  }

  Future<void> _schedule() async {
    final zone = await FlutterTimezone.getLocalTimezone();
    final location = tz.getLocation(zone.identifier);
    await _local.zonedSchedule(
      id: _dailyId,
      title: _title,
      body: _body,
      scheduledDate: nextNoon(tz.TZDateTime.now(location)),
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: 'daily_recipe',
    );
  }

  Future<bool> setEnabled(bool value) async {
    if (value) {
      if (!await _requestPermission()) return false;
      await _schedule();
      unawaited(_register());
    } else {
      await _local.cancel(id: _dailyId);
      await _local.cancel(id: 2);
    }
    enabled = value;
    notifyListeners();
    return true;
  }

  Future<void> showNow({String? title, String? body}) => _local.show(
    id: 2,
    title: title ?? _title,
    body: body ?? _body,
    notificationDetails: _details,
    payload: 'daily_recipe',
  );

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }
}
