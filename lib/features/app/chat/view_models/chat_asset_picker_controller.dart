import 'dart:async';
import 'dart:io';
import 'package:photo_manager/photo_manager.dart';
import 'package:travel_project/features/moment/models/custom_album_model.dart';
import '../chat.dart';

class ChatAssetPickerController extends GetxController
    with WidgetsBindingObserver {
  static ChatAssetPickerController get find =>
      Get.find<ChatAssetPickerController>();

  static const int _pageSize = 60;
  static const String _assetTileUpdatePrefix = 'chat-asset-tile-';
  static const double initialSheetSize = 0.55;
  static const double minSheetSize = 0.35;
  static const double maxSheetSize = 0.95;

  static String assetTileUpdateId(String assetId) {
    return '$_assetTileUpdatePrefix$assetId';
  }

  final albums = <CustomAlbumModel>[].obs;
  final selectedAlbum = Rxn<CustomAlbumModel>();
  final assets = <CustomAssetModel>[].obs;
  final _selectedMedia = <CustomAssetModel>[].obs;

  final captionController = TextEditingController();
  final captionFocusNode = FocusNode();
  final isCaptionEmojiPickerVisible = false.obs;

  int get selectedCount => _selectedMedia.length;

  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final hasMore = true.obs;
  final permissionDenied = false.obs;
  final hasLimitedAccess = false.obs;
  final errorMessage = RxnString();

  final attachmentType = ChatAttachmentType.media.obs;
  final isPickingFiles = false.obs;
  final isPickingNativeMedia = false.obs;
  final nativeMediaError = RxnString();

  final ImagePicker _imagePicker = ImagePicker();

  bool get usesNativeMediaPicker => Platform.isAndroid;

  final sheetController = DraggableScrollableController();

  CameraController? _cameraController;

  CameraController? get cameraController => _cameraController;

  final isCameraInitializing = false.obs;
  final isCameraReady = false.obs;
  final cameraErrorMessage = RxnString();

  CameraDescription? _selectedCameraDescription;
  bool _controllerClosed = false;

  int _nextPage = 0;
  int _loadGeneration = 0;
  bool _hasRequestedAssets = false;

  bool _cameraRequested = false;
  int _cameraGeneration = 0;

  bool get _shouldRunCamera =>
      !_controllerClosed &&
      _cameraRequested &&
      attachmentType.value == ChatAttachmentType.media;

  void setPickerVisible(bool visible) {
    if (usesNativeMediaPicker) return;

    _cameraRequested = visible;
    _syncCamera();
  }

  void _syncCamera() {
    if (_shouldRunCamera) {
      unawaited(initializeCamera(description: _selectedCameraDescription));
    } else {
      unawaited(disposeCamera());
    }
  }

  @override
  void onInit() {
    super.onInit();

    WidgetsBinding.instance.addObserver(this);
    unawaited(initializeCamera());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_controllerClosed) return;

    switch (state) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        unawaited(disposeCamera());
        break;

      case AppLifecycleState.resumed:
        _syncCamera();
        break;

      case AppLifecycleState.detached:
        break;
    }
  }

  Future<void> initializeCamera({CameraDescription? description}) async {
    if (!_shouldRunCamera ||
        isCameraInitializing.value ||
        isCameraReady.value) {
      return;
    }

    final generation = _cameraGeneration;

    isCameraInitializing.value = true;
    isCameraReady.value = false;
    cameraErrorMessage.value = null;

    CameraController? newController;

    try {
      final cameras = await availableCameras();

      if (cameras.isEmpty) {
        cameraErrorMessage.value = 'No camera is available.';
        return;
      }

      final selectedCamera =
          description ??
          cameras.firstWhere(
            (camera) => camera.lensDirection == CameraLensDirection.back,
            orElse: () => cameras.first,
          );

      newController = CameraController(
        selectedCamera,
        ResolutionPreset.low,
        enableAudio: false,
      );

      await newController.initialize();

      if (!_shouldRunCamera ||
          _controllerClosed ||
          generation != _cameraGeneration) {
        await newController.dispose();
        return;
      }

      final oldController = _cameraController;

      _cameraController = newController;
      _selectedCameraDescription = selectedCamera;
      isCameraReady.value = true;

      if (oldController != null && oldController != newController) {
        await oldController.dispose();
      }
    } on CameraException catch (error) {
      await newController?.dispose();

      cameraErrorMessage.value = switch (error.code) {
        'CameraAccessDenied' => 'Camera permission was denied.',
        'CameraAccessDeniedWithoutPrompt' =>
          'Camera permission is disabled. Enable it in Settings.',
        'CameraAccessRestricted' =>
          'Camera access is restricted on this device.',
        _ => error.description ?? 'Could not initialize the camera.',
      };

      debugPrint(
        'Camera initialization error: '
        '${error.code}: ${error.description}',
      );
    } catch (error, stackTrace) {
      await newController?.dispose();

      cameraErrorMessage.value = 'Could not initialize the camera.';

      debugPrint('Camera initialization error: $error');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      isCameraInitializing.value = false;
    }
  }

  Future<void> openCamera() async {
    if (attachmentType.value != ChatAttachmentType.media) {
      attachmentType.value = ChatAttachmentType.media;
    }

    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.camera);
    if (image == null) return;

    await ChatController.find.addLocalCameraImage(
      path: image.path,
      originalName: image.name,
      mimeType: image.mimeType,
    );
    Get.back<void>();
  }

  Future<void> disposeCamera({bool keepDescription = true}) async {
    _cameraGeneration++;

    final currentController = _cameraController;
    _cameraController = null;
    isCameraReady.value = false;

    if (!keepDescription) {
      _selectedCameraDescription = null;
    }

    await currentController?.dispose();
  }

  Future<void> ensureLoaded() async {
    if (usesNativeMediaPicker) return;
    if (_hasRequestedAssets || isLoading.value) return;
    _hasRequestedAssets = true;
    await _loadAlbumsAndFirstPage();
  }

  Future<void> retry() async {
    _hasRequestedAssets = true;
    await _loadAlbumsAndFirstPage();
  }

  Future<void> reloadAssets() async {
    _hasRequestedAssets = true;
    await _loadAlbumsAndFirstPage();
  }

  Future<void> _loadAlbumsAndFirstPage() async {
    final generation = ++_loadGeneration;
    final previousAlbumId = selectedAlbum.value?.assetPath.id;
    isLoading.value = true;
    permissionDenied.value = false;
    errorMessage.value = null;
    hasMore.value = true;

    try {
      final permission = await PhotoManager.requestPermissionExtend();
      if (!permission.hasAccess) {
        if (generation != _loadGeneration) return;
        permissionDenied.value = true;
        albums.clear();
        selectedAlbum.value = null;
        assets.clear();
        return;
      }

      hasLimitedAccess.value = permission.isLimited;
      final paths = await PhotoManager.getAssetPathList(
        onlyAll: false,
        type: RequestType.common,
      );

      final loadedAlbums = await Future.wait(
        paths.map((path) async {
          return CustomAlbumModel(
            title: path.name,
            assetPath: path,
            count: await path.assetCountAsync,
          );
        }),
      );

      if (generation != _loadGeneration) return;
      albums.assignAll(loadedAlbums.where((album) => album.count > 0));
      CustomAlbumModel? albumToSelect;
      if (previousAlbumId != null) {
        for (final album in albums) {
          if (album.assetPath.id == previousAlbumId) {
            albumToSelect = album;
            break;
          }
        }
      }
      selectedAlbum.value =
          albumToSelect ?? (albums.isEmpty ? null : albums.first);
      assets.clear();
      _nextPage = 0;

      if (selectedAlbum.value != null) {
        await _fetchNextPage(generation: generation);
      } else {
        hasMore.value = false;
      }
    } catch (error) {
      if (generation == _loadGeneration) {
        errorMessage.value = 'Could not load photos and videos.';
      }
      debugPrint('Chat asset picker load error: $error');
    } finally {
      if (generation == _loadGeneration) isLoading.value = false;
    }
  }

  Future<void> changeAlbum(CustomAlbumModel album) async {
    if (selectedAlbum.value?.assetPath.id == album.assetPath.id) return;

    final generation = ++_loadGeneration;
    selectedAlbum.value = album;
    assets.clear();
    _nextPage = 0;
    hasMore.value = true;
    errorMessage.value = null;
    isLoading.value = true;

    try {
      await _fetchNextPage(generation: generation);
    } catch (error) {
      if (generation == _loadGeneration) {
        errorMessage.value = 'Could not load this album.';
      }
      debugPrint('Chat album load error: $error');
    } finally {
      if (generation == _loadGeneration) isLoading.value = false;
    }
  }

  Future<void> loadMore() async {
    if (isLoading.value || isLoadingMore.value || !hasMore.value) return;

    final generation = _loadGeneration;
    isLoadingMore.value = true;
    try {
      await _fetchNextPage(generation: generation);
    } catch (error) {
      debugPrint('Chat asset pagination error: $error');
    } finally {
      if (generation == _loadGeneration) isLoadingMore.value = false;
    }
  }

  Future<void> _fetchNextPage({required int generation}) async {
    final album = selectedAlbum.value;
    if (album == null) return;

    final page = _nextPage;
    final entities = await album.assetPath.getAssetListPaged(
      page: page,
      size: _pageSize,
    );

    if (generation != _loadGeneration) return;

    final existingIds = assets.map((asset) => asset.id).toSet();
    final newAssets = entities
        .where((entity) => !existingIds.contains(entity.id))
        .map((entity) => CustomAssetModel(assetEntity: entity));
    assets.addAll(newAssets);
    _nextPage = page + 1;
    hasMore.value = entities.length == _pageSize && assets.length < album.count;
  }

  bool isSelected(CustomAssetModel asset) {
    return _selectedMedia.any((selected) => selected.id == asset.id);
  }

  int? selectionNumber(CustomAssetModel asset) {
    final index = _selectedMedia.indexWhere(
      (selected) => selected.id == asset.id,
    );
    return index < 0 ? null : index + 1;
  }

  void toggleSelection(CustomAssetModel asset) {
    final index = _selectedMedia.indexWhere(
      (selected) => selected.id == asset.id,
    );
    if (index < 0) {
      _selectedMedia.add(asset);
      update([assetTileUpdateId(asset.id)]);
    } else {
      final affectedTileIds = _selectedMedia
          .skip(index)
          .map((selected) => assetTileUpdateId(selected.id))
          .toList(growable: false);
      _selectedMedia.removeAt(index);
      update(affectedTileIds);
    }
  }

  void applyEditedAsset(CustomAssetModel editedAsset) {
    final assetIndex = assets.indexWhere((asset) => asset.id == editedAsset.id);
    if (assetIndex >= 0) assets[assetIndex] = editedAsset;

    final selectedIndex = _selectedMedia.indexWhere(
      (asset) => asset.id == editedAsset.id,
    );
    if (selectedIndex >= 0) {
      _selectedMedia[selectedIndex] = editedAsset;
    } else {
      _selectedMedia.add(editedAsset);
    }

    update([assetTileUpdateId(editedAsset.id)]);
  }

  void clearSelection() {
    final selectedSnapshot = _selectedMedia.toList(growable: false);
    final selectedTileIds = selectedSnapshot
        .map((asset) => assetTileUpdateId(asset.id))
        .toList(growable: false);

    for (final selectedAsset in selectedSnapshot) {
      final assetIndex = assets.indexWhere(
        (asset) => asset.id == selectedAsset.id,
      );
      if (assetIndex >= 0) {
        assets[assetIndex] = CustomAssetModel(
          assetEntity: selectedAsset.assetEntity,
        );
      }
    }

    _selectedMedia.clear();
    update(selectedTileIds);
  }

  ChatAssetPickerResult takeSelectionResult() {
    final selected = List<CustomAssetModel>.unmodifiable(_selectedMedia);
    final caption = captionController.text.trim();
    clearSelection();
    captionController.clear();
    isCaptionEmojiPickerVisible.value = false;
    return ChatAssetPickerResult(
      assets: selected,
      caption: caption.isEmpty ? null : caption,
    );
  }

  void toggleCaptionEmojiPicker() {
    isCaptionEmojiPickerVisible.toggle();
    if (isCaptionEmojiPickerVisible.value) captionFocusNode.unfocus();
  }

  void discardSelectionDraft() {
    clearSelection();
    captionController.clear();
    isCaptionEmojiPickerVisible.value = false;
  }

  Future<void> openSettings() => PhotoManager.openSetting();

  Future<void> manageLimitedAccess() async {
    await PhotoManager.presentLimited(type: RequestType.common);
    await reloadAssets();
  }

  void changeAttachmentType(ChatAttachmentType type) {
    if (attachmentType.value == type) return;

    attachmentType.value = type;
    _syncCamera();
  }

  Future<List<String>> pickFiles(FileType type) async {
    if (isPickingFiles.value) return const [];

    isPickingFiles.value = true;
    try {
      final result = await FilePicker.pickFiles(
        // allowMultiple: true,
        type: type,
      );
      // if (result == null) return const [];

      return result
          .map((file) => file.path)
          .whereType<String>()
          .toList(growable: false);
    } catch (error) {
      debugPrint('Chat file picker error: $error');
      return const [];
    } finally {
      isPickingFiles.value = false;
    }
  }

  Future<List<ChatLocalMedia>> pickNativeMedia() async {
    if (!usesNativeMediaPicker || isPickingNativeMedia.value) return const [];

    isPickingNativeMedia.value = true;
    nativeMediaError.value = null;

    try {
      final lostData = await _imagePicker.retrieveLostData();
      if (lostData.exception != null) throw lostData.exception!;

      final recoveredFiles =
          lostData.files ??
          (lostData.file == null ? const <XFile>[] : [lostData.file!]);
      final files = recoveredFiles.isNotEmpty
          ? recoveredFiles
          : await _imagePicker.pickMultipleMedia(
              limit: 10,
              requestFullMetadata: false,
            );

      return files
          .map(
            (file) => ChatLocalMedia(
              path: file.path,
              name: file.name,
              mimeType: file.mimeType,
            ),
          )
          .toList(growable: false);
    } catch (error, stackTrace) {
      nativeMediaError.value = 'Could not open photos and videos.';
      debugPrint('Android chat media picker error: $error');
      debugPrintStack(stackTrace: stackTrace);
      return const [];
    } finally {
      isPickingNativeMedia.value = false;
    }
  }

  @override
  void onClose() {
    _controllerClosed = true;

    WidgetsBinding.instance.removeObserver(this);
    sheetController.dispose();
    captionController.dispose();
    captionFocusNode.dispose();

    unawaited(disposeCamera(keepDescription: false));

    super.onClose();
  }
}
