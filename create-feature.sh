#!/bin/bash

# ==============================================================================
# CONFIGURATION
# ==============================================================================

# Cek input nama fitur
if [ -z "$1" ]; then
  echo "❌ Error: Masukkan nama fitur. Contoh: ./create_feature.sh transaction"
  exit 1
fi

# Variabel Nama
# Input: transaction -> snake_case: transaction, PascalCase: Transaction
FEATURE_NAME=$(echo "$1" | tr '[:upper:]' '[:lower:]')
PASCAL_NAME="$(tr '[:lower:]' '[:upper:]' <<< ${FEATURE_NAME:0:1})${FEATURE_NAME:1}"

# Path Dasar
BASE_DIR="lib/features/$FEATURE_NAME"
INJECTION_FILE="lib/injection_container.dart"

echo "🚀 Generating Feature: $PASCAL_NAME ($FEATURE_NAME)..."

# ==============================================================================
# 1. GENERATE FOLDER & FILES (Clean Architecture)
# ==============================================================================

# Buat Struktur Folder
mkdir -p "$BASE_DIR/data/datasources"
mkdir -p "$BASE_DIR/data/models"
mkdir -p "$BASE_DIR/data/repositories"
mkdir -p "$BASE_DIR/domain/entities"
mkdir -p "$BASE_DIR/domain/repositories"
mkdir -p "$BASE_DIR/domain/usecases"
mkdir -p "$BASE_DIR/presentation/bloc"
mkdir -p "$BASE_DIR/presentation/pages"

# --- DOMAIN LAYER ---

# Entity
cat <<EOF > "$BASE_DIR/domain/entities/${FEATURE_NAME}_entity.dart"
import 'package:equatable/equatable.dart';

class ${PASCAL_NAME}Entity extends Equatable {
  final int id;
  final String name;

  const ${PASCAL_NAME}Entity({required this.id, required this.name});

  @override
  List<Object?> get props => [id, name];
}
EOF

# Repository Interface
cat <<EOF > "$BASE_DIR/domain/repositories/${FEATURE_NAME}_repository.dart"
import 'package:dartz/dartz.dart';
import '../../../../core/failure.dart';
import '../entities/${FEATURE_NAME}_entity.dart';

abstract class ${PASCAL_NAME}Repository {
  Future<Either<Failure, ${PASCAL_NAME}Entity>> getData();
}
EOF

# UseCase
cat <<EOF > "$BASE_DIR/domain/usecases/get_${FEATURE_NAME}.dart"
import 'package:dartz/dartz.dart';
import '../../../../core/failure.dart';
import '../../../../core/usecase.dart';
import '../entities/${FEATURE_NAME}_entity.dart';
import '../repositories/${FEATURE_NAME}_repository.dart';

class Get${PASCAL_NAME}UseCase implements UseCase<${PASCAL_NAME}Entity, NoParams> {
  final ${PASCAL_NAME}Repository repository;

  Get${PASCAL_NAME}UseCase(this.repository);

  @override
  Future<Either<Failure, ${PASCAL_NAME}Entity>> call(NoParams params) async {
    return await repository.getData();
  }
}
EOF

# --- DATA LAYER ---

# Model
cat <<EOF > "$BASE_DIR/data/models/${FEATURE_NAME}_model.dart"
import '../../domain/entities/${FEATURE_NAME}_entity.dart';

class ${PASCAL_NAME}Model extends ${PASCAL_NAME}Entity {
  const ${PASCAL_NAME}Model({required int id, required String name}) : super(id: id, name: name);

  factory ${PASCAL_NAME}Model.fromJson(Map<String, dynamic> json) {
    return ${PASCAL_NAME}Model(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => { 'id': id, 'name': name };
}
EOF

# Remote DataSource
cat <<EOF > "$BASE_DIR/data/datasources/${FEATURE_NAME}_remote_datasource.dart"
import '../models/${FEATURE_NAME}_model.dart';

abstract class ${PASCAL_NAME}RemoteDataSource {
  Future<${PASCAL_NAME}Model> fetchData();
}

class ${PASCAL_NAME}RemoteDataSourceImpl implements ${PASCAL_NAME}RemoteDataSource {
  // final http.Client client; // Inject client here

  @override
  Future<${PASCAL_NAME}Model> fetchData() async {
    // Mock Data
    await Future.delayed(const Duration(seconds: 1));
    return const ${PASCAL_NAME}Model(id: 1, name: "Data $PASCAL_NAME");
  }
}
EOF

# Repository Implementation
cat <<EOF > "$BASE_DIR/data/repositories/${FEATURE_NAME}_repository_impl.dart"
import 'package:dartz/dartz.dart';
import '../../../../core/failure.dart';
import '../../domain/entities/${FEATURE_NAME}_entity.dart';
import '../../domain/repositories/${FEATURE_NAME}_repository.dart';
import '../datasources/${FEATURE_NAME}_remote_datasource.dart';

class ${PASCAL_NAME}RepositoryImpl implements ${PASCAL_NAME}Repository {
  final ${PASCAL_NAME}RemoteDataSource remoteDataSource;

  ${PASCAL_NAME}RepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, ${PASCAL_NAME}Entity>> getData() async {
    try {
      final remoteData = await remoteDataSource.fetchData();
      return Right(remoteData);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
EOF

# --- PRESENTATION LAYER ---

# Event
cat <<EOF > "$BASE_DIR/presentation/bloc/${FEATURE_NAME}_event.dart"
part of '${FEATURE_NAME}_bloc.dart';

abstract class ${PASCAL_NAME}Event extends Equatable {
  const ${PASCAL_NAME}Event();
  @override
  List<Object> get props => [];
}

class Get${PASCAL_NAME}Event extends ${PASCAL_NAME}Event {}
EOF

# State
cat <<EOF > "$BASE_DIR/presentation/bloc/${FEATURE_NAME}_state.dart"
part of '${FEATURE_NAME}_bloc.dart';

abstract class ${PASCAL_NAME}State extends Equatable {
  const ${PASCAL_NAME}State();
  @override
  List<Object> get props => [];
}

class ${PASCAL_NAME}Initial extends ${PASCAL_NAME}State {}
class ${PASCAL_NAME}Loading extends ${PASCAL_NAME}State {}
class ${PASCAL_NAME}Loaded extends ${PASCAL_NAME}State {
  final ${PASCAL_NAME}Entity data;
  const ${PASCAL_NAME}Loaded(this.data);
  @override
  List<Object> get props => [data];
}
class ${PASCAL_NAME}Error extends ${PASCAL_NAME}State {
  final String message;
  const ${PASCAL_NAME}Error(this.message);
  @override
  List<Object> get props => [message];
}
EOF

# BLoC
cat <<EOF > "$BASE_DIR/presentation/bloc/${FEATURE_NAME}_bloc.dart"
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/usecase.dart';
import '../../domain/entities/${FEATURE_NAME}_entity.dart';
import '../../domain/usecases/get_${FEATURE_NAME}.dart';

part '${FEATURE_NAME}_event.dart';
part '${FEATURE_NAME}_state.dart';

class ${PASCAL_NAME}Bloc extends Bloc<${PASCAL_NAME}Event, ${PASCAL_NAME}State> {
  final Get${PASCAL_NAME}UseCase get${PASCAL_NAME}UseCase;

  ${PASCAL_NAME}Bloc({required this.get${PASCAL_NAME}UseCase}) : super(${PASCAL_NAME}Initial()) {
    on<Get${PASCAL_NAME}Event>(_onGetData);
  }

  Future<void> _onGetData(Get${PASCAL_NAME}Event event, Emitter<${PASCAL_NAME}State> emit) async {
    emit(${PASCAL_NAME}Loading());
    final result = await get${PASCAL_NAME}UseCase(NoParams());
    result.fold(
      (failure) => emit(${PASCAL_NAME}Error(failure.message)),
      (data) => emit(${PASCAL_NAME}Loaded(data)),
    );
  }
}
EOF

# Page
cat <<EOF > "$BASE_DIR/presentation/pages/${FEATURE_NAME}_page.dart"
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/${FEATURE_NAME}_bloc.dart';
import '../../../../injection_container.dart';

class ${PASCAL_NAME}Page extends StatelessWidget {
  const ${PASCAL_NAME}Page({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<${PASCAL_NAME}Bloc>()..add(Get${PASCAL_NAME}Event()),
      child: Scaffold(
        appBar: AppBar(title: const Text('${PASCAL_NAME} Feature')),
        body: BlocBuilder<${PASCAL_NAME}Bloc, ${PASCAL_NAME}State>(
          builder: (context, state) {
            if (state is ${PASCAL_NAME}Loading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is ${PASCAL_NAME}Loaded) {
              return Center(child: Text("Data: \${state.data.name}"));
            } else if (state is ${PASCAL_NAME}Error) {
              return Center(child: Text(state.message));
            }
            return const Center(child: Text("Initial State"));
          },
        ),
      ),
    );
  }
}
EOF

# ==============================================================================
# 2. HANDLE DEPENDENCY INJECTION (GetIt)
# ==============================================================================

echo "💉 Setup Dependency Injection..."

# Jika file injection belum ada, buat baru dengan MARKER
if [ ! -f "$INJECTION_FILE" ]; then
  cat <<EOF > "$INJECTION_FILE"
import 'package:get_it/get_it.dart';

// !!! IMPORTS_HERE !!!

final sl = GetIt.instance;

Future<void> init() async {
  // !!! REGISTRATIONS_HERE !!!
}
EOF
  echo "📄 File injection_container.dart dibuat."
fi

# Variabel String untuk Import
NEW_IMPORTS="import 'features/$FEATURE_NAME/data/datasources/${FEATURE_NAME}_remote_datasource.dart';
import 'features/$FEATURE_NAME/data/repositories/${FEATURE_NAME}_repository_impl.dart';
import 'features/$FEATURE_NAME/domain/repositories/${FEATURE_NAME}_repository.dart';
import 'features/$FEATURE_NAME/domain/usecases/get_${FEATURE_NAME}.dart';
import 'features/$FEATURE_NAME/presentation/bloc/${FEATURE_NAME}_bloc.dart';"

# Variabel String untuk Registration
NEW_REGISTRATIONS="  // Feature: $PASCAL_NAME
  // Bloc
  sl.registerFactory(() => ${PASCAL_NAME}Bloc(get${PASCAL_NAME}UseCase: sl()));
  // Use cases
  sl.registerLazySingleton(() => Get${PASCAL_NAME}UseCase(sl()));
  // Repository
  sl.registerLazySingleton<${PASCAL_NAME}Repository>(
    () => ${PASCAL_NAME}RepositoryImpl(remoteDataSource: sl()),
  );
  // Data sources
  sl.registerLazySingleton<${PASCAL_NAME}RemoteDataSource>(
    () => ${PASCAL_NAME}RemoteDataSourceImpl(),
  );"

# Gunakan perl untuk replace marker dengan (Code + Newline + Marker)
# Ini aman untuk Mac dan Linux, daripada menggunakan sed -i yang berbeda syntax

# 1. Inject Import
export NEW_IMPORTS
perl -i -pe 's|// !!! IMPORTS_HERE !!!|$ENV{NEW_IMPORTS}\n// !!! IMPORTS_HERE !!!|g' "$INJECTION_FILE"

# 2. Inject Registration
export NEW_REGISTRATIONS
perl -i -pe 's|// !!! REGISTRATIONS_HERE !!!|$ENV{NEW_REGISTRATIONS}\n// !!! REGISTRATIONS_HERE !!!|g' "$INJECTION_FILE"

echo "✅ Fitur '$PASCAL_NAME' Berhasil dibuat & Terdaftar di DI!"