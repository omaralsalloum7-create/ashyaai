import 'package:equatable/equatable.dart';
import 'package:image_picker/image_picker.dart';

abstract class AddAdState extends Equatable {
  const AddAdState();
  @override
  List<Object?> get props => [];
}

class AddAdInitial extends AddAdState {
  final List<XFile> images;
  const AddAdInitial({this.images = const []});
  @override
  List<Object?> get props => [images];
}

class AddAdLoading extends AddAdState {
  const AddAdLoading();
}

class AddAdUploading extends AddAdState {
  final double progress;
  const AddAdUploading(this.progress);
  @override
  List<Object?> get props => [progress];
}

class AddAdSuccess extends AddAdState {
  const AddAdSuccess();
}

class AddAdError extends AddAdState {
  final String message;
  final List<XFile> images;
  const AddAdError(this.message, {this.images = const []});
  @override
  List<Object?> get props => [message, images];
}
