import 'package:equatable/equatable.dart';

/// API Models for Collage Backend Integration
/// These models match the backend API structure from collage.md documentation

/// Main Collage model matching backend API structure
class CollageApiModel extends Equatable {
  final String uuid;
  final String? user;
  final String title;
  final String? description;
  final String gridType;
  final int gridRows;
  final int gridColumns;
  final int spacing;
  final String backgroundColor;
  final int borderWidth;
  final String borderColor;
  final int outputWidth;
  final int outputHeight;
  final int quality;
  final String status;
  final String? finalCollageUrl;
  final int? fileSize;
  final int totalImages;
  final bool isComplete;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<CollageImageApiModel> images;

  const CollageApiModel({
    required this.uuid,
    this.user,
    required this.title,
    this.description,
    required this.gridType,
    required this.gridRows,
    required this.gridColumns,
    this.spacing = 15,
    this.backgroundColor = '#FFFFFF',
    this.borderWidth = 0,
    this.borderColor = '#000000',
    this.outputWidth = 1920,
    this.outputHeight = 1080,
    this.quality = 95,
    this.status = 'draft',
    this.finalCollageUrl,
    this.fileSize,
    this.totalImages = 0,
    this.isComplete = false,
    required this.createdAt,
    required this.updatedAt,
    this.images = const [],
  });

  factory CollageApiModel.fromJson(Map<String, dynamic> json) {
    return CollageApiModel(
      uuid: json['uuid'] as String,
      user: json['user'] as String?,
      title: json['title'] as String,
      description: json['description'] as String?,
      gridType: json['grid_type'] as String,
      gridRows: json['grid_rows'] as int,
      gridColumns: json['grid_columns'] as int,
      spacing: json['spacing'] as int? ?? 15,
      backgroundColor: json['background_color'] as String? ?? '#FFFFFF',
      borderWidth: json['border_width'] as int? ?? 0,
      borderColor: json['border_color'] as String? ?? '#000000',
      outputWidth: json['output_width'] as int? ?? 1920,
      outputHeight: json['output_height'] as int? ?? 1080,
      quality: json['quality'] as int? ?? 95,
      status: json['status'] as String? ?? 'draft',
      finalCollageUrl: json['final_collage_url'] as String?,
      fileSize: json['file_size'] as int?,
      totalImages: json['total_images'] as int? ?? 0,
      isComplete: json['is_complete'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      images: (json['images'] as List<dynamic>?)
          ?.map((e) => CollageImageApiModel.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'user': user,
      'title': title,
      'description': description,
      'grid_type': gridType,
      'grid_rows': gridRows,
      'grid_columns': gridColumns,
      'spacing': spacing,
      'background_color': backgroundColor,
      'border_width': borderWidth,
      'border_color': borderColor,
      'output_width': outputWidth,
      'output_height': outputHeight,
      'quality': quality,
      'status': status,
      'final_collage_url': finalCollageUrl,
      'file_size': fileSize,
      'total_images': totalImages,
      'is_complete': isComplete,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'images': images.map((e) => e.toJson()).toList(),
    };
  }

  CollageApiModel copyWith({
    String? uuid,
    String? user,
    String? title,
    String? description,
    String? gridType,
    int? gridRows,
    int? gridColumns,
    int? spacing,
    String? backgroundColor,
    int? borderWidth,
    String? borderColor,
    int? outputWidth,
    int? outputHeight,
    int? quality,
    String? status,
    String? finalCollageUrl,
    int? fileSize,
    int? totalImages,
    bool? isComplete,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<CollageImageApiModel>? images,
  }) {
    return CollageApiModel(
      uuid: uuid ?? this.uuid,
      user: user ?? this.user,
      title: title ?? this.title,
      description: description ?? this.description,
      gridType: gridType ?? this.gridType,
      gridRows: gridRows ?? this.gridRows,
      gridColumns: gridColumns ?? this.gridColumns,
      spacing: spacing ?? this.spacing,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      borderWidth: borderWidth ?? this.borderWidth,
      borderColor: borderColor ?? this.borderColor,
      outputWidth: outputWidth ?? this.outputWidth,
      outputHeight: outputHeight ?? this.outputHeight,
      quality: quality ?? this.quality,
      status: status ?? this.status,
      finalCollageUrl: finalCollageUrl ?? this.finalCollageUrl,
      fileSize: fileSize ?? this.fileSize,
      totalImages: totalImages ?? this.totalImages,
      isComplete: isComplete ?? this.isComplete,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      images: images ?? this.images,
    );
  }

  @override
  List<Object?> get props => [
        uuid,
        user,
        title,
        description,
        gridType,
        gridRows,
        gridColumns,
        spacing,
        backgroundColor,
        borderWidth,
        borderColor,
        outputWidth,
        outputHeight,
        quality,
        status,
        finalCollageUrl,
        fileSize,
        totalImages,
        isComplete,
        createdAt,
        updatedAt,
        images,
      ];
}

/// Collage Image model matching backend API structure
class CollageImageApiModel extends Equatable {
  final String uuid;
  final String imageUrl;
  final String originalFilename;
  final int gridRow;
  final int gridColumn;
  final int gridPosition;
  final String aspectRatio;
  final String cropMode;
  final int rotation;
  final bool flipHorizontal;
  final bool flipVertical;
  final double brightness;
  final double contrast;
  final double saturation;
  final double? cropX;
  final double? cropY;
  final double? cropWidth;
  final double? cropHeight;
  final int fileSize;
  final String contentType;
  final DateTime createdAt;

  const CollageImageApiModel({
    required this.uuid,
    required this.imageUrl,
    required this.originalFilename,
    this.gridRow = 0,
    this.gridColumn = 0,
    this.gridPosition = 0,
    this.aspectRatio = 'original',
    this.cropMode = 'fit',
    this.rotation = 0,
    this.flipHorizontal = false,
    this.flipVertical = false,
    this.brightness = 1.0,
    this.contrast = 1.0,
    this.saturation = 1.0,
    this.cropX,
    this.cropY,
    this.cropWidth,
    this.cropHeight,
    this.fileSize = 0,
    this.contentType = 'image/jpeg',
    required this.createdAt,
  });

  factory CollageImageApiModel.fromJson(Map<String, dynamic> json) {
    return CollageImageApiModel(
      uuid: json['uuid'] as String,
      imageUrl: json['image_url'] as String,
      originalFilename: json['original_filename'] as String,
      gridRow: json['grid_row'] as int? ?? 0,
      gridColumn: json['grid_column'] as int? ?? 0,
      gridPosition: json['grid_position'] as int? ?? 0,
      aspectRatio: json['aspect_ratio'] as String? ?? 'original',
      cropMode: json['crop_mode'] as String? ?? 'fit',
      rotation: json['rotation'] as int? ?? 0,
      flipHorizontal: json['flip_horizontal'] as bool? ?? false,
      flipVertical: json['flip_vertical'] as bool? ?? false,
      brightness: (json['brightness'] as num?)?.toDouble() ?? 1.0,
      contrast: (json['contrast'] as num?)?.toDouble() ?? 1.0,
      saturation: (json['saturation'] as num?)?.toDouble() ?? 1.0,
      cropX: (json['crop_x'] as num?)?.toDouble(),
      cropY: (json['crop_y'] as num?)?.toDouble(),
      cropWidth: (json['crop_width'] as num?)?.toDouble(),
      cropHeight: (json['crop_height'] as num?)?.toDouble(),
      fileSize: json['file_size'] as int? ?? 0,
      contentType: json['content_type'] as String? ?? 'image/jpeg',
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'image_url': imageUrl,
      'original_filename': originalFilename,
      'grid_row': gridRow,
      'grid_column': gridColumn,
      'grid_position': gridPosition,
      'aspect_ratio': aspectRatio,
      'crop_mode': cropMode,
      'rotation': rotation,
      'flip_horizontal': flipHorizontal,
      'flip_vertical': flipVertical,
      'brightness': brightness,
      'contrast': contrast,
      'saturation': saturation,
      'crop_x': cropX,
      'crop_y': cropY,
      'crop_width': cropWidth,
      'crop_height': cropHeight,
      'file_size': fileSize,
      'content_type': contentType,
      'created_at': createdAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
        uuid,
        imageUrl,
        originalFilename,
        gridRow,
        gridColumn,
        gridPosition,
        aspectRatio,
        cropMode,
        rotation,
        flipHorizontal,
        flipVertical,
        brightness,
        contrast,
        saturation,
        cropX,
        cropY,
        cropWidth,
        cropHeight,
        fileSize,
        contentType,
        createdAt,
      ];
}

/// Collage Template model for predefined layouts
class CollageTemplateApiModel extends Equatable {
  final int id;
  final String name;
  final String gridType;
  final int gridRows;
  final int gridColumns;
  final bool isPremium;
  final String? thumbnailUrl;
  final Map<String, dynamic>? layoutData;

  const CollageTemplateApiModel({
    required this.id,
    required this.name,
    required this.gridType,
    required this.gridRows,
    required this.gridColumns,
    this.isPremium = false,
    this.thumbnailUrl,
    this.layoutData,
  });

  factory CollageTemplateApiModel.fromJson(Map<String, dynamic> json) {
    return CollageTemplateApiModel(
      id: json['id'] as int,
      name: json['name'] as String,
      gridType: json['grid_type'] as String,
      gridRows: json['grid_rows'] as int,
      gridColumns: json['grid_columns'] as int,
      isPremium: json['is_premium'] as bool? ?? false,
      thumbnailUrl: json['thumbnail_url'] as String?,
      layoutData: json['layout_data'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'grid_type': gridType,
      'grid_rows': gridRows,
      'grid_columns': gridColumns,
      'is_premium': isPremium,
      'thumbnail_url': thumbnailUrl,
      'layout_data': layoutData,
    };
  }

  @override
  List<Object?> get props => [
        id,
        name,
        gridType,
        gridRows,
        gridColumns,
        isPremium,
        thumbnailUrl,
        layoutData,
      ];
}

/// User Collage Preferences model
class CollagePreferencesApiModel extends Equatable {
  final String? defaultGridType;
  final int? defaultQuality;
  final String? defaultFormat;
  final Map<String, dynamic>? defaultSettings;
  final int totalCollagesCreated;
  final DateTime lastUsed;

  const CollagePreferencesApiModel({
    this.defaultGridType,
    this.defaultQuality,
    this.defaultFormat,
    this.defaultSettings,
    this.totalCollagesCreated = 0,
    required this.lastUsed,
  });

  factory CollagePreferencesApiModel.fromJson(Map<String, dynamic> json) {
    return CollagePreferencesApiModel(
      defaultGridType: json['default_grid_type'] as String?,
      defaultQuality: json['default_quality'] as int?,
      defaultFormat: json['default_format'] as String?,
      defaultSettings: json['default_settings'] as Map<String, dynamic>?,
      totalCollagesCreated: json['total_collages_created'] as int? ?? 0,
      lastUsed: DateTime.parse(json['last_used'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'default_grid_type': defaultGridType,
      'default_quality': defaultQuality,
      'default_format': defaultFormat,
      'default_settings': defaultSettings,
      'total_collages_created': totalCollagesCreated,
      'last_used': lastUsed.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
        defaultGridType,
        defaultQuality,
        defaultFormat,
        defaultSettings,
        totalCollagesCreated,
        lastUsed,
      ];
}

/// API Response models for paginated results
class CollageListResponse extends Equatable {
  final int count;
  final String? next;
  final String? previous;
  final List<CollageApiModel> results;

  const CollageListResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  factory CollageListResponse.fromJson(Map<String, dynamic> json) {
    return CollageListResponse(
      count: json['count'] as int,
      next: json['next'] as String?,
      previous: json['previous'] as String?,
      results: (json['results'] as List<dynamic>)
          .map((e) => CollageApiModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  bool get hasNext => next != null;
  bool get hasPrevious => previous != null;

  @override
  List<Object?> get props => [count, next, previous, results];
}

class TemplateListResponse extends Equatable {
  final int count;
  final String? next;
  final String? previous;
  final List<CollageTemplateApiModel> results;

  const TemplateListResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  factory TemplateListResponse.fromJson(Map<String, dynamic> json) {
    return TemplateListResponse(
      count: json['count'] as int,
      next: json['next'] as String?,
      previous: json['previous'] as String?,
      results: (json['results'] as List<dynamic>)
          .map((e) => CollageTemplateApiModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'count': count,
      'next': next,
      'previous': previous,
      'results': results.map((e) => e.toJson()).toList(),
    };
  }

  bool get hasNext => next != null;

  @override
  List<Object?> get props => [count, next, previous, results];
}

/// Image upload response
class ImageUploadResponse extends Equatable {
  final bool success;
  final String message;
  final Map<String, dynamic>? data;

  const ImageUploadResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory ImageUploadResponse.fromJson(Map<String, dynamic> json) {
    return ImageUploadResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: json['data'] as Map<String, dynamic>?,
    );
  }

  @override
  List<Object?> get props => [success, message, data];
}

/// Processing response
class ProcessingResponse extends Equatable {
  final bool success;
  final String message;
  final Map<String, dynamic>? data;

  const ProcessingResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory ProcessingResponse.fromJson(Map<String, dynamic> json) {
    return ProcessingResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: json['data'] as Map<String, dynamic>?,
    );
  }

  @override
  List<Object?> get props => [success, message, data];
}

/// Download response
class DownloadResponse extends Equatable {
  final bool success;
  final String downloadUrl;
  final int fileSize;
  final String filename;

  const DownloadResponse({
    required this.success,
    required this.downloadUrl,
    required this.fileSize,
    required this.filename,
  });

  factory DownloadResponse.fromJson(Map<String, dynamic> json) {
    return DownloadResponse(
      success: json['success'] as bool,
      downloadUrl: json['download_url'] as String,
      fileSize: json['file_size'] as int,
      filename: json['filename'] as String,
    );
  }

  @override
  List<Object?> get props => [success, downloadUrl, fileSize, filename];
}