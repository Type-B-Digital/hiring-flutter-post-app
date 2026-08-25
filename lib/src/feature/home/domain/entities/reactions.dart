import 'package:equatable/equatable.dart';

class Reactions extends Equatable {
  final int dislikes;
  final int likes;

  const Reactions({this.likes = 0, this.dislikes = 0});

  @override
  List<Object?> get props => [likes, dislikes];
}
