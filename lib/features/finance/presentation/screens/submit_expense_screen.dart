import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/navigation/app_navigator.dart';
import '../../../../shared/widgets/brand_header.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../duty/domain/entities/assignment.dart';
import '../../domain/entities/expense_type.dart';
import '../bloc/finance_bloc.dart';

class SubmitExpenseScreen extends StatelessWidget {
  const SubmitExpenseScreen({super.key, this.assignment});

  /// The duty this expense belongs to (passed as a route argument).
  final Assignment? assignment;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<FinanceBloc>(
      create: (_) => getIt<FinanceBloc>()..add(const ExpenseTypesRequested()),
      child: _SubmitExpenseView(assignment: assignment),
    );
  }
}

class _SubmitExpenseView extends StatefulWidget {
  const _SubmitExpenseView({this.assignment});

  final Assignment? assignment;

  @override
  State<_SubmitExpenseView> createState() => _SubmitExpenseViewState();
}

class _SubmitExpenseViewState extends State<_SubmitExpenseView> {
  final _formKey = GlobalKey<FormState>();

  // Track all claims including fixed and custom
  final List<_ExpenseClaim> _claims = [];
  bool _hasInitializedClaims = false;

  // For the "Add Custom Category" section state
  ExpenseType? _newCategoryType;
  final _newCategoryAmountController = TextEditingController();
  final _newCategoryDescriptionController = TextEditingController();
  XFile? _newCategoryReceipt;

  @override
  void dispose() {
    for (final claim in _claims) {
      claim.dispose();
    }
    _newCategoryAmountController.dispose();
    _newCategoryDescriptionController.dispose();
    super.dispose();
  }

  void _initClaims(List<ExpenseType> availableTypes) {
    if (_hasInitializedClaims || availableTypes.isEmpty) return;
    _hasInitializedClaims = true;

    final existingExpenses = widget.assignment?.expenses ?? [];
    if (existingExpenses.isNotEmpty) {
      for (final expense in existingExpenses) {
        ExpenseType? matchedType;
        try {
          matchedType = availableTypes.firstWhere(
            (t) => t.id == expense.expenseTypeId,
          );
        } catch (_) {
          matchedType = ExpenseType(
            id: expense.expenseTypeId,
            name:
                expense.expenseTypeName ?? 'Expense #${expense.expenseTypeId}',
          );
        }

        _claims.add(
          _ExpenseClaim(
            id: expense.id,
            type: matchedType,
            isCustom: false,
            initialAmount: expense.amount.toStringAsFixed(0),
            initialDescription: expense.description ?? '',
          ),
        );
      }
    } else {
      // By default, create a row for the top 5 important expense categories
      // so the user can directly enter amounts without pressing "Add" repeatedly.
      for (final type in availableTypes.take(5)) {
        _claims.add(_ExpenseClaim(type: type, isCustom: false));
      }
    }
  }

  Future<void> _pickImage(bool isNewSection, {int? index}) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 70,
    );
    if (image != null) {
      setState(() {
        if (isNewSection) {
          _newCategoryReceipt = image;
        } else if (index != null) {
          _claims[index].receipt = image;
        }
      });
    }
  }

  void _addCustomClaim() {
    if (_newCategoryType == null) return;
    if (_newCategoryAmountController.text.isEmpty) return;

    setState(() {
      final claim = _ExpenseClaim(
        type: _newCategoryType,
        isCustom: true,
        initialAmount: _newCategoryAmountController.text,
        initialDescription: _newCategoryDescriptionController.text,
        initialReceipt: _newCategoryReceipt,
      );
      _claims.add(claim);

      // Reset the "Add" form
      _newCategoryType = null;
      _newCategoryAmountController.clear();
      _newCategoryDescriptionController.clear();
      _newCategoryReceipt = null;
    });
  }

  void _removeClaim(int index) {
    setState(() {
      _claims[index].dispose();
      _claims.removeAt(index);
    });
  }

  void _submit() {
    // Only submit rows that have a valid amount > 0
    final activeClaims = _claims
        .where(
          (c) =>
              c.amountController.text.isNotEmpty &&
              double.tryParse(c.amountController.text) != null &&
              double.parse(c.amountController.text) > 0,
        )
        .toList();

    if (activeClaims.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.pleaseEnterAtLeastOneExpense)),
      );
      return;
    }

    final bloc = context.read<FinanceBloc>();
    for (final claim in activeClaims) {
      if (claim.id != null) {
        bloc.add(
          ExpenseUpdated(
            id: claim.id!,
            expenseTypeId: claim.type!.id,
            amount: double.parse(claim.amountController.text.trim()),
            description: claim.descriptionController.text.trim().isEmpty
                ? null
                : claim.descriptionController.text.trim(),
            receiptPath: claim.receipt?.path,
          ),
        );
      } else {
        bloc.add(
          ExpenseSubmitted(
            assignmentId: widget.assignment?.id ?? 0,
            expenseTypeId: claim.type!.id,
            amount: double.parse(claim.amountController.text.trim()),
            description: claim.descriptionController.text.trim().isEmpty
                ? null
                : claim.descriptionController.text.trim(),
            receiptPath: claim.receipt?.path,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = context.l10n;

    // Custom background colors for a modern look
    final backgroundColor = isDark
        ? const Color(0xFF0B1120)
        : colorScheme.surface;
    final cardColor = isDark
        ? const Color(0xFF1E293B).withValues(alpha: 0.4)
        : colorScheme.surfaceContainerLow;

    // Improved input field colors (less gray, more theme-aware)
    final inputFillColor = isDark
        ? Colors.black.withValues(alpha: 0.3)
        : colorScheme.surfaceContainerHighest.withValues(alpha: 0.5);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BrandHeader(
            title: l10n.fileOutOfPocketExpense,
            subtitle: widget.assignment != null
                ? '${widget.assignment?.route.name ?? "No Route"} • ${widget.assignment?.driverName ?? "No Driver"}'
                : null,
            showBack: true,
            onBack: () => getIt<AppNavigator>().pop(true),
          ),
          Expanded(
            child: BlocListener<FinanceBloc, FinanceState>(
              listenWhen: (p, c) => p.status != c.status,
              listener: (context, state) {
                if (state.status == FinanceStatus.success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        state.successMessage ??
                            l10n.expenseSubmittedSuccessfully,
                      ),
                      backgroundColor: Colors.green,
                    ),
                  );
                  Future.delayed(const Duration(milliseconds: 600), () {
                    if (context.mounted) {
                      getIt<AppNavigator>().pop(true);
                    }
                  });
                } else if (state.status == FinanceStatus.failure) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        state.errorMessage ?? l10n.failedToSubmitExpense,
                      ),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: BlocBuilder<FinanceBloc, FinanceState>(
                builder: (context, state) {
                  if (state.expenseTypes.isNotEmpty) {
                    _initClaims(state.expenseTypes);
                  }

                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 24),
                          // Existing Claims
                          ..._claims.asMap().entries.map((entry) {
                            final index = entry.key;
                            final claim = entry.value;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: _ExpenseItemCard(
                                claim: claim,
                                onPickImage: () =>
                                    _pickImage(false, index: index),
                                onDelete: () => _removeClaim(index),
                                cardColor: cardColor,
                                inputFillColor: inputFillColor,
                              ),
                            );
                          }),

                          const SizedBox(height: 8),

                          // Add Custom Section
                          if (state.expenseTypes.isNotEmpty)
                            _AddCustomSection(
                              expenseTypes: state.expenseTypes,
                              selectedType: _newCategoryType,
                              amountController: _newCategoryAmountController,
                              descriptionController:
                                  _newCategoryDescriptionController,
                              receipt: _newCategoryReceipt,
                              onTypeChanged: (val) =>
                                  setState(() => _newCategoryType = val),
                              onPickImage: () => _pickImage(true),
                              onAddRow: _addCustomClaim,
                              cardColor: cardColor,
                              inputFillColor: inputFillColor,
                            ),

                          const SizedBox(height: 40),

                          PrimaryButton(
                            label: l10n.submitSecureExpenseClaim,
                            isLoading: state.isSubmitting,
                            enabled: !state.isSubmitting,
                            onPressed: _submit,
                            backgroundColor: const Color(0xFF6366F1),
                          ),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpenseClaim {
  final int? id;
  final ExpenseType? type;
  final bool isCustom;
  final TextEditingController amountController;
  final TextEditingController descriptionController;
  XFile? receipt;

  _ExpenseClaim({
    this.id,
    this.type,
    this.isCustom = false,
    String? initialAmount,
    String? initialDescription,
    XFile? initialReceipt,
  }) : amountController = TextEditingController(text: initialAmount),
       descriptionController = TextEditingController(text: initialDescription),
       receipt = initialReceipt;

  void dispose() {
    amountController.dispose();
    descriptionController.dispose();
  }
}

class _ExpenseItemCard extends StatelessWidget {
  const _ExpenseItemCard({
    required this.claim,
    required this.onPickImage,
    required this.onDelete,
    required this.cardColor,
    required this.inputFillColor,
  });

  final _ExpenseClaim claim;
  final VoidCallback onPickImage;
  final VoidCallback onDelete;
  final Color cardColor;
  final Color inputFillColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.onSurface.withValues(alpha: 0.05),
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                claim.type?.name ?? l10n.expense,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: colorScheme.onSurface,
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: Icon(
                  Icons.delete_outline,
                  size: 18,
                  color: colorScheme.error.withValues(alpha: 0.7),
                ),
                onPressed: onDelete,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              // Amount field
              Expanded(
                flex: 2,
                child: TextFormField(
                  controller: claim.amountController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(
                    color: Colors.greenAccent,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: InputDecoration(
                    prefixText: '₹ ',
                    prefixStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                    hintText: '0',
                    hintStyle: TextStyle(
                      color: colorScheme.onSurface.withValues(alpha: 0.24),
                    ),
                    filled: true,
                    fillColor: inputFillColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Description field
              Expanded(
                flex: 4,
                child: TextFormField(
                  controller: claim.descriptionController,
                  style: TextStyle(
                    color: colorScheme.onSurface.withValues(alpha: 0.7),
                    fontSize: 13,
                  ),
                  decoration: InputDecoration(
                    hintText: l10n.egTollReceipt,
                    hintStyle: TextStyle(
                      color: colorScheme.onSurface.withValues(alpha: 0.24),
                    ),
                    filled: true,
                    fillColor: inputFillColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Camera button
              _CompactCameraButton(image: claim.receipt, onTap: onPickImage),
            ],
          ),
        ],
      ),
    );
  }
}

class _AddCustomSection extends StatelessWidget {
  const _AddCustomSection({
    required this.expenseTypes,
    required this.selectedType,
    required this.amountController,
    required this.descriptionController,
    required this.receipt,
    required this.onTypeChanged,
    required this.onPickImage,
    required this.onAddRow,
    required this.cardColor,
    required this.inputFillColor,
  });

  final List<ExpenseType> expenseTypes;
  final ExpenseType? selectedType;
  final TextEditingController amountController;
  final TextEditingController descriptionController;
  final XFile? receipt;
  final ValueChanged<ExpenseType?> onTypeChanged;
  final VoidCallback onPickImage;
  final VoidCallback onAddRow;
  final Color cardColor;
  final Color inputFillColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.blueAccent.withValues(alpha: 0.2),
          style: BorderStyle.solid,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.add, size: 18, color: Colors.blueAccent.shade100),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.addOtherCustomCategory,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    letterSpacing: 0.5,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            l10n.category,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          DropdownButtonFormField<ExpenseType>(
            key: ValueKey(selectedType?.id ?? -1),
            initialValue: selectedType,
            isExpanded: true,
            style: TextStyle(color: colorScheme.onSurface),
            dropdownColor: theme.cardColor,
            decoration: InputDecoration(
              filled: true,
              fillColor: inputFillColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            items: expenseTypes
                .map(
                  (t) => DropdownMenuItem(
                    value: t,
                    child: Text(t.name, overflow: TextOverflow.ellipsis),
                  ),
                )
                .toList(),
            onChanged: onTypeChanged,
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.amountInr,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextFormField(
                      controller: amountController,
                      keyboardType: TextInputType.number,
                      style: TextStyle(color: colorScheme.onSurface),
                      decoration: InputDecoration(
                        hintText: l10n.enterAmountInr,
                        hintStyle: TextStyle(
                          color: colorScheme.onSurface.withValues(alpha: 0.24),
                        ),
                        filled: true,
                        fillColor: inputFillColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.additionalDescription,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextFormField(
                      controller: descriptionController,
                      style: TextStyle(color: colorScheme.onSurface),
                      decoration: InputDecoration(
                        hintText: l10n.egTollFuel,
                        hintStyle: TextStyle(
                          color: colorScheme.onSurface.withValues(alpha: 0.24),
                        ),
                        filled: true,
                        fillColor: inputFillColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _ReceiptCaptureSection(onPickImage: onPickImage, image: receipt),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onAddRow,
              icon: const Icon(Icons.add),
              label: Text(l10n.addCustomClaimRow),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                side: const BorderSide(color: Colors.blueAccent),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReceiptCaptureSection extends StatelessWidget {
  const _ReceiptCaptureSection({required this.onPickImage, this.image});
  final VoidCallback onPickImage;
  final XFile? image;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    final hasImage = image != null;

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: colorScheme.onSurface.withValues(alpha: 0.1)),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          if (hasImage) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                File(image!.path),
                width: 40,
                height: 40,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.scannedReceiptCapture,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                ),
                Text(
                  hasImage ? l10n.receiptAdded : l10n.noReceipt,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: onPickImage,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      hasImage ? Icons.refresh : Icons.camera_alt,
                      size: 16,
                      color: colorScheme.onSurface,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      hasImage ? l10n.retake : l10n.cameraPick,
                      style: TextStyle(
                        fontSize: 12,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactCameraButton extends StatelessWidget {
  const _CompactCameraButton({this.image, required this.onTap});
  final XFile? image;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasImage = image != null;

    return InkWell(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: hasImage
              ? Colors.transparent
              : colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: hasImage
                ? Colors.green
                : colorScheme.onSurface.withValues(alpha: 0.1),
          ),
        ),
        child: hasImage
            ? ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: Image.file(File(image!.path), fit: BoxFit.cover),
              )
            : Icon(
                Icons.camera_alt_outlined,
                size: 20,
                color: colorScheme.onSurfaceVariant,
              ),
      ),
    );
  }
}
