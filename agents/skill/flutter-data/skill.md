---
name: flutter-data
description: Defines DayMark's feature data layer using data sources, models, and repository implementations
---

The Data layer owns:

- Data source contract: abstract definition of remote data operations.
- Data source implementation: actual FastAPI communication and response handling.
- Models: API/data representation and mapping to and from Domain entities.
- Repository implementation: implementation of the Domain repository contract.
  Rules

1. Implement the Domain repository abstraction in repository_impl.dart.
2. Keep the data source contract separate from its implementation.
3. Use the shared DioClient for API requests; do not create feature-specific Dio clients.
4. Follow the existing AuthInterceptor, token handling, API configuration, and error-handling conventions.
5. Use the configured FastAPI endpoints. Flutter must not connect directly to PostgreSQL or Supabase Storage.
6. Keep JSON serialization and API response parsing in Data models, not Domain entities.
7. Map Data models to Domain entities inside the Data layer.
8. Handle API, network, parsing, and upload errors consistently with existing project conventions.
9. Use multipart requests through FastAPI for file uploads when required by the feature.
10. Add tests for model parsing/mapping, data source behavior, and repository implementation.
    Expected structure
    data/
    ├── datasources/
    │ ├── feature_remote_data_source.dart
    │ └── feature_remote_data_source_impl.dart
    ├── models/
    └── repositories/
    └── feature_repository_impl.dart
    File responsibilities

- feature_remote_data_source.dart: abstract data source contract; declares remote operations.
- feature_remote_data_source_impl.dart: implements the contract and performs requests through the shared DioClient.
- feature_model.dart: represents API data, parses JSON, and maps to/from Domain entities as needed.
- feature_repository_impl.dart: implements the Domain repository contract and coordinates data sources and model/entity mapping.
