import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/ui_utils.dart';
import '../../domain/entities/post_display.dart';
import '../viewmodels/post_form_viewmodel.dart';

class PostFormPage extends ConsumerStatefulWidget {
  const PostFormPage({super.key, this.postId});

  final String? postId;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _PostFormPageState();
}

class _PostFormPageState extends ConsumerState<PostFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  File? _selectedImage;
  String? _existingImageUrl;
  bool _imageWasRemoved = false;

  bool get isEditMode => widget.postId != null;

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
        _imageWasRemoved = false;
      });
    }
  }

  void _submit(PostDisplay? originalPost) {
    setState(() {
      _autovalidateMode = AutovalidateMode.always;
    });

    final form = _formKey.currentState;

    if (form == null || !form.validate()) return;

    // 통합된 ViewModel의 submit method 호출
    ref
        .read(postFormViewModelProvider(widget.postId).notifier)
        .submit(
          originalPost: originalPost,
          title: _titleController.text.trim(),
          content: _contentController.text.trim(),
          imageFile: _selectedImage,
          imageWasRemoved: _imageWasRemoved,
        );
  }

  Widget _buildImagePreview() {
    Widget? imageWidget;
    if (_selectedImage != null) {
      imageWidget = Image.file(
        _selectedImage!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    } else if (_existingImageUrl != null && !_imageWasRemoved) {
      imageWidget = CachedNetworkImage(
        imageUrl: _existingImageUrl!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        placeholder: (context, url) =>
            const Center(child: CircularProgressIndicator()),
        errorWidget: (context, url, error) =>
            const Center(child: Icon(Icons.error)),
      );
    }

    if (imageWidget != null) {
      return Stack(
        fit: StackFit.expand,
        children: [
          imageWidget,
          Positioned(
            top: 4,
            right: 4,
            child: IconButton(
              onPressed: () {
                setState(() {
                  _selectedImage = null;
                  _imageWasRemoved = true;
                });
              },
              tooltip: 'Remove Image',
              icon: const Icon(Icons.cancel, color: Colors.white, size: 28),
              style: IconButton.styleFrom(
                backgroundColor: Colors.black.withAlpha(128),
                padding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      );
    } else {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_photo_alternate_outlined,
              size: 48,
              color: Colors.grey,
            ),
            SizedBox(height: 8),
            Text('Tap to add an image'),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(PostFormViewModelProvider(widget.postId));

    ref.listen<AsyncValue<PostDisplay?>>(
      postFormViewModelProvider(widget.postId),
      (previous, next) {
        // loading 중이 아닐 때만 반음
        print('previous: $previous');
        print('next: $next');
        print('next.isLoading: ${next.isLoading}');
        // if (next.isLoading) return;

        next.whenOrNull(
          error: (error, stackTrace) {
            // submit 후 발생한 에러만 스낵바로 표시
            if (previous is AsyncLoading) {
              final message = error is Failure
                  ? error.message
                  : 'An unknown error occurred.';
              showErrorSnackbar(context, message: message);
            }
          },
          data: (postData) {
            print('postData: $postData');
            print('isEditMode: $isEditMode');

            // previous가 nullable일 수 있으므로 null 체크 추가
            if (previous == null) return;

            // 1. 제출 성공 후 pop 처리
            // 상태가 Loading -> Data로 바뀌고, 그 Loading 상태가 이전 값을 가지고 있었다면,
            // 이는 '제출 성공'을 의미합니다.
            if (previous is AsyncLoading &&
                previous.hasValue &&
                next is AsyncData) {
              if (context.canPop()) {
                context.pop();
              }
            }

            // 2. 제출 실패 후 에러 처리
            // 상태가 Loading -> Error로 바뀌고, 그 Loading 상태가 이전 값을 가지고 있었다면,
            // 이는 '제출 실패'를 의미합니다.
            if (previous is AsyncLoading &&
                previous.hasValue &&
                next is AsyncError) {
              final error = next.error;
              final message = error is Failure
                  ? error.message
                  : 'An unknown error occurred.';
              showErrorSnackbar(context, message: message);
            }

            // 수정 모드이고, 아직 _originalPst가 설정되지 않았다면 -> 초기 데이터 로드 성공
            // 그 외의 경우에 previous가 로딩 중이었다면 -> 제출 성공
            // if (isEditMode) {
            //   if (_originalPost == null) {
            //   } else {
            //     if (previous is AsyncLoading) {
            //       if (context.canPop()) context.pop();
            //     }
            //   }
            // } else {
            //   print('previous.hasValue: ${previous?.hasValue}');
            //   if (previous is AsyncLoading && previous?.hasValue == true) {
            //     if (context.canPop()) context.pop();
            //   }
            // }
          },
        );
      },
    );

    return formState.when(
      skipLoadingOnReload: true,
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(child: Text('Error: $error')),
      ),
      data: (initialPost) {
        // ✨ 수정 모드일 때 컨트롤러 초기화
        if (isEditMode &&
            initialPost != null &&
            _titleController.text.isEmpty) {
          _titleController.text = initialPost.title;
          _contentController.text = initialPost.content;
          _existingImageUrl = initialPost.imageUrl;
        }

        // loading 상태 통합
        final isSubmitting = formState is AsyncLoading;

        print('isSubmitting: $isSubmitting');

        return Scaffold(
          appBar: AppBar(title: Text(isEditMode ? 'Edit Post' : 'Create Post')),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              autovalidateMode: _autovalidateMode,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 200,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade400),
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.grey.shade100,
                    ),
                    child: InkWell(
                      onTap: isSubmitting ? null : _pickImage,
                      child: _buildImagePreview(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      border: OutlineInputBorder(),
                    ),
                    enabled: !isSubmitting,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a title';
                      }
                      return null;
                    },
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _contentController,
                    decoration: const InputDecoration(
                      labelText: 'Content',
                      border: OutlineInputBorder(),
                      alignLabelWithHint: true,
                    ),
                    maxLines: 10,
                    minLines: 5,
                    enabled: !isSubmitting,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter content.';
                      }
                      return null;
                    },
                    keyboardType: TextInputType.multiline,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: isSubmitting ? null : () => _submit(initialPost),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: isSubmitting
                        ? const SizedBox.square(
                            dimension: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(isEditMode ? 'Update' : 'Submit'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
