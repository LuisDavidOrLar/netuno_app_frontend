import 'dart:async'; //*
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/user.dart'; //*
import '../../domain/repositories/auth_repository.dart';
import 'auth_providers.dart'; //*
import 'auth_state.dart';

class AuthNotifier extends AsyncNotifier<User?> { //*
  late final AuthRepository _repository; //*

  @override
  FutureOr<User?> build() async { //*
    _repository = ref.watch(authRepositoryProvider);
    return null; //estado inicial: no logueado //*
  }

  Future<void> login(String username, String password) async {
    state = const AsyncValue.loading(); //*
    state = await AsyncValue.guard(() async { //*
      return await _repository.login(username, password); //*
    });
  }

  Future<void> register(String username, String email, String password) async {
    state = const AsyncValue.loading(); //*
    state = await AsyncValue.guard(() async { //*
      return await _repository.register(username, email, password); //*
    });
  }

  Future<void> logout() async {
    state = const AsyncValue.loading(); //*
    state = await AsyncValue.guard(() async { //*
      await _repository.logout(); //*
      return null; //*
    });
  }
}
