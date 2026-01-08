import 'package:equatable/equatable.dart';
import 'package:food_ordering_app/core/errors/failures.dart';
import 'package:dartz/dartz.dart'; // For Either

abstract class UseCase<Type, Params> {
  Future<Either<Failure, Type>> call(Params params);
}

class NoParams extends Equatable {
  @override
  List<Object?> get props => [];
}

