import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Expense Tracker',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomePage(),
    );
  }
}

class Expense {
  String category;
  double amount;
  DateTime date;

  Expense({required this.category, required this.amount, required this.date});
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<Expense> expenses = [];
  final List<String> _categories = ['Food', 'Travel', 'Shopping', 'Bills', 'Other'];
  List<Expense> filteredExpenses = [];

  @override
  void initState() {
    super.initState();
    filteredExpenses = expenses;
  }

  void _addOrEditExpense({Expense? expense}) {
    String selectedCategory = expense?.category ?? _categories[0];
    double? amount = expense?.amount;
    DateTime selectedDate = expense?.date ?? DateTime.now();
    bool isCustomCategory = !_categories.contains(selectedCategory);
    TextEditingController customCategoryController =
        TextEditingController(text: isCustomCategory ? selectedCategory : '');

    showDialog(
      context: context,
      builder: (context) {
        final amountController =
            TextEditingController(text: amount?.toString() ?? '');

        return StatefulBuilder(builder: (context, setStateDialog) {
          return AlertDialog(
            title: Text(expense == null ? 'Add Expense' : 'Edit Expense'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: isCustomCategory ? 'Custom' : selectedCategory,
                    items: [
                      ..._categories
                          .map((cat) => DropdownMenuItem(
                                value: cat,
                                child: Text(cat),
                              ))
                          .toList(),
                      const DropdownMenuItem(
                        value: 'Custom',
                        child: Text('Custom'),
                      ),
                    ],
                    onChanged: (val) {
                      setStateDialog(() {
                        if (val == 'Custom') {
                          isCustomCategory = true;
                        } else {
                          isCustomCategory = false;
                          selectedCategory = val!;
                        }
                      });
                    },
                    decoration: const InputDecoration(labelText: 'Category'),
                  ),
                  if (isCustomCategory)
                    TextField(
                      controller: customCategoryController,
                      decoration:
                          const InputDecoration(labelText: 'Custom Category'),
                    ),
                  TextField(
                    controller: amountController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Amount'),
                  ),
                  SizedBox(
                    height: 70,
                    child: Row(
                      children: [
                        Text(
                            "Date: ${selectedDate.year}-${selectedDate.month}-${selectedDate.day}"),
                        IconButton(
                          icon: const Icon(Icons.calendar_today),
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: selectedDate,
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (picked != null) {
                              setStateDialog(() {
                                selectedDate = picked;
                              });
                            }
                          },
                        )
                      ],
                    ),
                  )
                ],
              ),
            ),
            actions: [
              TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () {
                  if (amountController.text.isEmpty ||
                      double.tryParse(amountController.text) == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Enter valid amount")),
                    );
                    return;
                  }

                  amount = double.parse(amountController.text);

                  String finalCategory = isCustomCategory
                      ? customCategoryController.text.trim()
                      : selectedCategory;

                  if (finalCategory.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Enter category name")),
                    );
                    return;
                  }

                  setState(() {
                    if (expense == null) {
                      expenses.add(Expense(
                          category: finalCategory,
                          amount: amount!,
                          date: selectedDate));
                      if (!_categories.contains(finalCategory)) {
                        _categories.add(finalCategory);
                      }
                    } else {
                      expense.category = finalCategory;
                      expense.amount = amount!;
                      expense.date = selectedDate;
                      if (!_categories.contains(finalCategory)) {
                        _categories.add(finalCategory);
                      }
                    }
                    filteredExpenses = expenses;
                  });
                  Navigator.pop(context);
                },
                child: Text(expense == null ? 'Add' : 'Save'),
              ),
            ],
          );
        });
      },
    );
  }

  double get totalExpense =>
      expenses.fold(0, (sum, element) => sum + element.amount);

  void _filterByCategory() {
    showDialog(
      context: context,
      builder: (context) {
        String selectedCategory = _categories[0];

        return AlertDialog(
          title: const Text("Filter by Category"),
          content: DropdownButtonFormField<String>(
            value: selectedCategory,
            items: _categories
                .map((cat) => DropdownMenuItem(
                      value: cat,
                      child: Text(cat),
                    ))
                .toList(),
            onChanged: (val) {
              selectedCategory = val!;
            },
          ),
          actions: [
            TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text("Cancel")),
            ElevatedButton(
                onPressed: () {
                  setState(() {
                    filteredExpenses = expenses
                        .where((e) =>
                            e.category.toLowerCase() ==
                            selectedCategory.toLowerCase())
                        .toList();
                  });
                  Navigator.pop(context);
                },
                child: const Text("Filter")),
          ],
        );
      },
    );
  }

  void _filterByDate() {
    DateTime selectedDate = DateTime.now();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Filter by Date"),
          content: SizedBox(
            height: 70,
            child: Row(
              children: [
                Text(
                    "Date: ${selectedDate.year}-${selectedDate.month}-${selectedDate.day}"),
                IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      setState(() {
                        selectedDate = picked;
                      });
                    }
                  },
                )
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text("Cancel")),
            ElevatedButton(
                onPressed: () {
                  setState(() {
                    filteredExpenses = expenses
                        .where((e) =>
                            e.date.year == selectedDate.year &&
                            e.date.month == selectedDate.month &&
                            e.date.day == selectedDate.day)
                        .toList();
                  });
                  Navigator.pop(context);
                },
                child: const Text("Filter")),
          ],
        );
      },
    );
  }

  void _resetFilter() {
    setState(() {
      filteredExpenses = expenses;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_alt),
            onPressed: () {
              showModalBottomSheet(
                  context: context,
                  builder: (_) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          leading: const Icon(Icons.category),
                          title: const Text("Filter by Category"),
                          onTap: () {
                            Navigator.pop(context);
                            _filterByCategory();
                          },
                        ),
                        ListTile(
                          leading: const Icon(Icons.date_range),
                          title: const Text("Filter by Date"),
                          onTap: () {
                            Navigator.pop(context);
                            _filterByDate();
                          },
                        ),
                        ListTile(
                          leading: const Icon(Icons.refresh),
                          title: const Text("Reset Filter"),
                          onTap: () {
                            Navigator.pop(context);
                            _resetFilter();
                          },
                        )
                      ],
                    );
                  });
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            Text(
              'Total Expense: PKR ${totalExpense.toStringAsFixed(2)}',
              style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.red),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: filteredExpenses.isEmpty
                  ? const Center(
                      child: Text('No expenses found'),
                    )
                  : ListView.builder(
                      itemCount: filteredExpenses.length,
                      itemBuilder: (context, index) {
                        final e = filteredExpenses[index];
                        return Dismissible(
                          key: UniqueKey(),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            color: Colors.red,
                            alignment: Alignment.centerRight,
                            padding:
                                const EdgeInsets.symmetric(horizontal: 10),
                            child: const Icon(Icons.delete,
                                color: Colors.white),
                          ),
                          onDismissed: (direction) {
                            setState(() {
                              expenses.remove(e);
                              filteredExpenses.remove(e);
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text("Expense deleted")),
                            );
                          },
                          child: Card(
                            child: ListTile(
                              title: Text(e.category),
                              subtitle: Text(
                                  "${e.date.year}-${e.date.month}-${e.date.day}"),
                              trailing: Text(
                                  "PKR ${e.amount.toStringAsFixed(2)}"),
                              onTap: () {
                                _addOrEditExpense(expense: e);
                              },
                            ),
                          ),
                        );
                      },
                    ),
            )
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _addOrEditExpense();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
