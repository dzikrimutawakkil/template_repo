import 'package:financial_tracker/features/transactions/presentation/bloc/transaction_bloc.dart';
import 'package:financial_tracker/features/transactions/presentation/bloc/transaction_event.dart';
import 'package:financial_tracker/features/transactions/presentation/bloc/transaction_state.dart';
import 'package:financial_tracker/injection_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class TransactionPage extends StatelessWidget {
  const TransactionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<TransactionBloc>()..add(const GetTransactionEvent()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Financial Tracker'),
          centerTitle: true,
        ),
        body: _buildBody(),
        floatingActionButton: _buildFloatingActionButton(context),
      ),
    );
  }
  
  Widget _buildBody() {
    return BlocConsumer<TransactionBloc, TransactionState>(
      listener: (context, state) {
        if (state is TransactionError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage ?? "Unknown Error"), backgroundColor: Colors.red),
          );
        }
        if (state is TransactionAddedSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Transaction Added!"), backgroundColor: Colors.green),
          );
          Navigator.of(context).pop(); // Close the dialog
        }
      },
      builder: (context, state) {
        if (state is TransactionLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is TransactionLoaded) {
          if (state.transactions.isEmpty) {
            return const Center(child: Text("No transactions yet."));
          }
          return ListView.builder(
            itemCount: state.transactions.length,
            itemBuilder: (context, index) {
              final item = state.transactions[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Icon(item.categoryName == "Income" ? Icons.arrow_upward : Icons.arrow_downward),
                  ),
                  title: Text(item.categoryName),
                  subtitle: Text("${item.description.isNotEmpty ? item.description : item.date}"),
                  trailing: Text(
                    NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(item.amount),
                    style: TextStyle(
                      color: item.categoryName == "Salary" ? Colors.green : Colors.red, // Simple logic for color
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            },
          );
        }
        return const SizedBox();
      },
    );
  }

  // A simple FAB that opens a Dialog to add data
  Widget _buildFloatingActionButton(BuildContext parentContext) {
    // Note: We need parentContext because the Dialog is a new Route
    // and we need to access the BLoC from the parent.
    return Builder(
      builder: (context) {
        return FloatingActionButton(
          child: const Icon(Icons.add),
          onPressed: () => _showAddDialog(context),
        );
      },
    );
  }

  void _showAddDialog(BuildContext context) {
    final amountController = TextEditingController();
    final descController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) {
        // We wrap the dialog in BlocProvider.value to give it access to the existing BLoC
        return BlocProvider.value(
          value: BlocProvider.of<TransactionBloc>(context),
          child: AlertDialog(
            title: const Text("Add Expense"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Amount (Rp)"),
                ),
                TextField(
                  controller: descController,
                  decoration: const InputDecoration(labelText: "Description"),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: () {
                  // For the test, we hardcode Wallet=1 and Category=1 (Food)
                  // In a real app, you would use a DropdownButton here.
                  final data = {
                    "wallet_id": 1,
                    "category_id": 1, 
                    "amount": double.tryParse(amountController.text) ?? 0,
                    "transaction_date": DateTime.now().toIso8601String().split('T')[0], // YYYY-MM-DD
                    "description": descController.text,
                  };

                  context.read<TransactionBloc>().add(AddTransactionEvent(data));
                },
                child: const Text("Save"),
              ),
            ],
          ),
        );
      },
    );
  }
}