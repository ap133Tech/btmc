// lib/features/profile/domain/usecases/upload_profile_document.dart

import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/typedefs/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/profile_repository.dart';

class UploadDocumentParams extends Equatable {
  const UploadDocumentParams({
    required this.documentType,
    required this.filePath,
    this.documentNumber,
    this.issueDate,
    this.expiryDate,
    this.notes,
  });

  final String documentType;
  final String filePath;
  final String? documentNumber;
  final String? issueDate;
  final String? expiryDate;
  final String? notes;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{'document_type': documentType};
    if (documentNumber != null && documentNumber!.isNotEmpty) {
      map['document_number'] = documentNumber;
    }
    if (issueDate != null && issueDate!.isNotEmpty) {
      map['issue_date'] = issueDate;
    }
    if (expiryDate != null && expiryDate!.isNotEmpty) {
      map['expiry_date'] = expiryDate;
    }
    if (notes != null && notes!.isNotEmpty) {
      map['notes'] = notes;
    }
    return map;
  }

  @override
  List<Object?> get props => [
    documentType,
    filePath,
    documentNumber,
    issueDate,
    expiryDate,
    notes,
  ];
}

@injectable
class UploadProfileDocument extends UseCase<void, UploadDocumentParams> {
  const UploadProfileDocument(this._repository);

  final ProfileRepository _repository;

  @override
  ResultFuture<void> call(UploadDocumentParams params) =>
      _repository.uploadDocument(params);
}
