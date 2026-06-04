import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

enum ProfilePhotoSheetAction { gallery, camera, remove }

/// Gallery / camera / remove picker for profile photos.
Future<ProfilePhotoSheetAction?> showProfilePhotoSourceSheet(
  BuildContext context, {
  bool allowRemove = false,
}) {
  return showModalBottomSheet<ProfilePhotoSheetAction>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () =>
                  Navigator.pop(context, ProfilePhotoSheetAction.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () => Navigator.pop(context, ProfilePhotoSheetAction.camera),
            ),
            if (allowRemove)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Color(0xFFDC2626)),
                title: const Text(
                  'Remove photo',
                  style: TextStyle(color: Color(0xFFDC2626)),
                ),
                onTap: () => Navigator.pop(context, ProfilePhotoSheetAction.remove),
              ),
          ],
        ),
      ),
    ),
  );
}

ImageSource? imageSourceForAction(ProfilePhotoSheetAction action) {
  return switch (action) {
    ProfilePhotoSheetAction.gallery => ImageSource.gallery,
    ProfilePhotoSheetAction.camera => ImageSource.camera,
    ProfilePhotoSheetAction.remove => null,
  };
}
