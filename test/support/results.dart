import 'package:glitch_vpn/core/result.dart';

T valueOf<T, F extends Object>(Result<T, F> result) =>
    (result as Ok<T, F>).value;

F failureOf<T, F extends Object>(Result<T, F> result) =>
    (result as Err<T, F>).failure;
