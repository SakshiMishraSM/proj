// lib/presentation/home_screen/service/serviceModel.dart

import 'package:equatable/equatable.dart';

class ServiceResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<Service> results;

  ServiceResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  factory ServiceResponse.fromJson(Map<String, dynamic> json) {
    return ServiceResponse(
      count: json['count'] ?? 0,
      next: json['next'],
      previous: json['previous'],
      results: (json['results'] as List?)
              ?.map((x) => Service.fromJson(x))
              .toList() ??
          [],
    );
  }
}

class Service extends Equatable {
  final int id;
  final String name;
  final String description;
  final String thumbnail;

  const Service({
    required this.id,
    required this.name,
    required this.description,
    required this.thumbnail,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      thumbnail: json['thumbnail'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'thumbnail': thumbnail,
    };
  }

  @override
  List<Object?> get props => [id, name, description, thumbnail];
}
