import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Optimized reactive widget builders to reduce unnecessary rebuilds and improve performance
/// These builders use specific reactive patterns to minimize frame drops
class OptimizedReactiveBuilder {
  /// Build widget that only rebuilds when specific reactive variable changes
  /// Use this instead of Obx() when you want to observe only one specific variable
  static Widget single<T>(
    Rx<T> reactive,
    Widget Function(T value) builder,
  ) {
    return Obx(() => builder(reactive.value));
  }

  /// Build widget that only rebuilds when any of the specified reactive variables change
  /// More efficient than multiple nested Obx() widgets
  static Widget multi(
    List<dynamic> reactiveVariables,
    Widget Function() builder,
  ) {
    return Obx(() {
      // Access all reactive variables to register listeners
      for (var reactive in reactiveVariables) {
        if (reactive is RxBool) reactive.value;
        if (reactive is RxString) reactive.value;
        if (reactive is RxInt) reactive.value;
        if (reactive is RxDouble) reactive.value;
        if (reactive is RxList) reactive.length;
      }
      return builder();
    });
  }

  /// Build widget that only rebuilds when loading state changes
  /// Optimized for loading indicators and states
  static Widget loading(
    RxBool isLoading,
    Widget Function(bool loading) builder,
  ) {
    return Obx(() => builder(isLoading.value));
  }

  /// Build widget that conditionally rebuilds based on a reactive boolean
  /// Useful for showing/hiding widgets based on state
  static Widget conditional(
    RxBool condition,
    Widget Function() whenTrue,
    Widget Function()? whenFalse,
  ) {
    return Obx(() {
      if (condition.value) {
        return whenTrue();
      } else if (whenFalse != null) {
        return whenFalse();
      } else {
        return const SizedBox.shrink();
      }
    });
  }

  /// Build list widget that only rebuilds when list changes
  /// More efficient for lists that change frequently
  static Widget list<T>(
    RxList<T> reactiveList,
    Widget Function(List<T> items) builder,
  ) {
    return Obx(() => builder(reactiveList.toList()));
  }

  /// Build widget with error handling that only rebuilds when error state changes
  /// Optimized for error display components
  static Widget error(
    RxBool hasError,
    RxString errorMessage,
    Widget Function(bool hasError, String message) builder,
  ) {
    return Obx(() => builder(hasError.value, errorMessage.value));
  }

  /// Build widget with debounced rebuilds to prevent excessive updates
  /// Use for widgets that update very frequently (like search fields)
  static Widget debounced<T>(
    Rx<T> reactive,
    Duration debounceDuration,
    Widget Function(T value) builder,
  ) {
    return GetBuilder<_DebouncedController<T>>(
      init: _DebouncedController<T>(reactive, debounceDuration),
      builder: (controller) => builder(controller.debouncedValue),
    );
  }

  /// Build widget that automatically handles loading, error, and data states
  /// Perfect for API data display components
  static Widget apiState<T>(
    RxBool isLoading,
    RxBool hasError,
    RxString errorMessage,
    Rx<T?> data,
    Widget Function(T data) dataBuilder,
    Widget Function()? loadingBuilder,
    Widget Function(String error)? errorBuilder,
  ) {
    return Obx(() {
      if (isLoading.value) {
        return loadingBuilder?.call() ?? const CircularProgressIndicator();
      }
      
      if (hasError.value) {
        return errorBuilder?.call(errorMessage.value) ?? 
               Text('Error: ${errorMessage.value}');
      }
      
      final currentData = data.value;
      if (currentData != null) {
        return dataBuilder(currentData);
      }
      
      return const SizedBox.shrink();
    });
  }
}

/// Internal controller for debounced reactive updates
class _DebouncedController<T> extends GetxController {
  final Rx<T> _reactive;
  final Duration _debounceDuration;
  T _debouncedValue;
  
  T get debouncedValue => _debouncedValue;

  _DebouncedController(this._reactive, this._debounceDuration) 
      : _debouncedValue = _reactive.value {
    
    // Set up debounced listener
    debounce(
      _reactive,
      (_) {
        _debouncedValue = _reactive.value;
        update(); // Trigger GetBuilder update
      },
      time: _debounceDuration,
    );
  }
}