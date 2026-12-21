import 'package:flutter/material.dart';

void main() {
  runApp(const CarHealthApp());
}

class ServiceRecord {
  final String item;
  final int odometer;
  final DateTime date;
  final String? type; // e.g. 5W-30 Synthetic
  final String? brand;
  final String? quantity;
  final double? cost;
  final String? workshop;
  final int? interval; // next due after this many km
  final String? notes;

  ServiceRecord({
    required this.item,
    required this.odometer,
    required this.date,
    this.type,
    this.brand,
    this.quantity,
    this.cost,
    this.workshop,
    this.interval,
    this.notes,
  });
}

class CarHealthApp extends StatelessWidget {
  const CarHealthApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CAR HEALTH',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF101827),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF20B8A6),
          brightness: Brightness.dark,
        ),
      ),
      home: const CarHealthHome(),
    );
  }
}

class CarHealthHome extends StatefulWidget {
  const CarHealthHome({super.key});

  @override
  State<CarHealthHome> createState() => _CarHealthHomeState();
}

class _CarHealthHomeState extends State<CarHealthHome> {
  int selectedIndex = 0;

  String selectedBrand = 'Tata';
  String selectedModel = 'Nexon';
  String selectedFuel = 'Diesel';

  int selectedYear = 2020;
  int odometer = 35000;

  final Map<String, List<String>> vehicleData = {
    'Tata': ['Nexon', 'Punch', 'Harrier', 'Safari', 'Hexa', 'Tiago', 'Altroz'],
    'Maruti Suzuki': ['Swift', 'Baleno', 'Brezza', 'Ertiga', 'Dzire', 'Wagon R'],
    'Hyundai': ['Creta', 'i20', 'Venue', 'Verna', 'i10', 'Alcazar'],
    'Mahindra': ['Thar', 'XUV700', 'Scorpio', 'Bolero', 'XUV300'],
    'Toyota': ['Innova Crysta', 'Fortuner', 'Glanza', 'Hyryder', 'Etios'],
    'Kia': ['Seltos', 'Sonet', 'Carens', 'EV6'],
    'Honda': ['City', 'Amaze', 'Elevate', 'Jazz'],
    'Volkswagen': ['Polo', 'Virtus', 'Taigun', 'Tiguan'],
    'Skoda': ['Slavia', 'Kushaq', 'Octavia', 'Superb'],
    'Renault': ['Kwid', 'Triber', 'Kiger'],
    'Nissan': ['Magnite', 'Sunny'],
    'MG': ['Hector', 'Astor', 'Comet', 'ZS EV'],
    'BMW': ['3 Series', '5 Series', 'X1', 'X5'],
    'Mercedes-Benz': ['C-Class', 'E-Class', 'GLA', 'GLE'],
    'Audi': ['A4', 'A6', 'Q3', 'Q5'],
  };

  final List<String> fuelTypes = [
    'Petrol',
    'Diesel',
    'CNG',
    'LPG',
    'Hybrid',
    'Electric',
  ];

  final List<String> maintenanceItems = [
    'Engine Oil',
    'Oil Filter',
    'Air Filter',
    'Cabin AC Filter',
    'Primary Diesel Filter',
    'Secondary Diesel Filter',
    'Brake Pads',
    'Brake Fluid',
    'Coolant',
    'Transmission Oil',
    'Clutch',
    'Battery',
    'Tyres',
    'Timing Belt / Chain',
    'Suspension',
    'Spark Plugs',
  ];

  // Saved service records (key = item name)
  final Map<String, ServiceRecord> serviceRecords = {};

  // Default: next service due after this many km
  final Map<String, int> serviceIntervals = {
    'Engine Oil': 10000,
    'Oil Filter': 10000,
    'Air Filter': 15000,
  };

  // Dropdown options for the "type" field of each item
  final Map<String, List<String>> typeOptions = {
    'Engine Oil': [
      '5W-30 Synthetic',
      '5W-40 Synthetic',
      '10W-40 Semi Synthetic',
      '15W-40 Mineral',
      '20W-40 Mineral',
      '0W-20 Fully Synthetic',
    ],
    'Oil Filter': ['OEM', 'Bosch', 'Mann', 'Purolator', 'Other'],
    'Air Filter': ['OEM', 'Bosch', 'K&N', 'Mann', 'Other'],
    'Brake Pads': ['OEM', 'Ceramic', 'Semi-metallic', 'Other'],
    'Coolant': ['OEM', 'Green', 'Red / Pink', 'Other'],
    'Battery': ['Amaron', 'Exide', 'Luminous', 'Other'],
    'Tyres': ['MRF', 'Apollo', 'CEAT', 'JK Tyre', 'Michelin', 'Other'],
  };

  String formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}-'
          '${d.month.toString().padLeft(2, '0')}-${d.year}';

  /// Opens the edit sheet for an item, then saves the result.
  Future<void> openServiceEditor(String item) async {
    final existing = serviceRecords[item];

    final result = await showModalBottomSheet<ServiceRecord>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1C293B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => ServiceEditSheet(
        item: item,
        existing: existing,
        currentOdometer: odometer,
        typeOptions: typeOptions[item] ?? const [],
        defaultInterval: serviceIntervals[item],
        formatDate: formatDate,
      ),
    );

    if (result == null) return; // cancelled

    setState(() {
      // Each maintenance item is saved independently.
      serviceRecords[item] = result;
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$item updated at ${result.odometer} km',
        ),
      ),
    );
  }

  String serviceSubtitle(String item) {
    final record = serviceRecords[item];
    if (record == null) return 'No service record added';

    final lines = <String>[];
    if (record.type != null && record.type!.isNotEmpty) {
      lines.add('Type: ${record.type}');
    }
    if (record.brand != null && record.brand!.isNotEmpty) {
      lines.add('Brand: ${record.brand}');
    }
    lines.add('Last: ${record.odometer} km • ${formatDate(record.date)}');
    if (record.quantity != null && record.quantity!.isNotEmpty) {
      lines.add('Quantity: ${record.quantity}');
    }
    if (record.cost != null) {
      lines.add('Cost: ₹${record.cost!.toStringAsFixed(2)}');
    }

    final interval = record.interval ?? serviceIntervals[item];
    if (interval != null) {
      lines.add('Next due: ${record.odometer + interval} km');
    }
    if (record.workshop != null && record.workshop!.isNotEmpty) {
      lines.add('Workshop: ${record.workshop}');
    }
    if (record.notes != null && record.notes!.isNotEmpty) {
      lines.add('Note: ${record.notes}');
    }
    return lines.join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      dashboardPage(),
      garagePage(),
      maintenancePage(),
      fuelPage(),
      expensesPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF101827),
        title: const Row(
          children: [
            Icon(Icons.directions_car, color: Color(0xFF20B8A6)),
            SizedBox(width: 10),
            Text(
              'CAR HEALTH',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_outlined),
          ),
        ],
      ),

      body: SafeArea(
        child: pages[selectedIndex],
      ),

      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF1C293B),
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.garage_outlined),
            label: 'Garage',
          ),
          NavigationDestination(
            icon: Icon(Icons.build_outlined),
            label: 'Service',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_gas_station_outlined),
            label: 'Fuel',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            label: 'Expenses',
          ),
        ],
      ),
    );
  }

  Widget dashboardPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Welcome to CAR HEALTH',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Your complete vehicle management system',
            style: TextStyle(color: Colors.grey.shade400),
          ),
          const SizedBox(height: 22),

          vehicleCard(),

          const SizedBox(height: 24),

          const Text(
            'Vehicle Overview',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: overviewCard(
                  Icons.speed,
                  'Odometer',
                  '$odometer km',
                  Colors.blue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: overviewCard(
                  Icons.build_circle_outlined,
                  'Maintenance',
                  serviceRecords.isEmpty
                      ? 'No records'
                      : '${serviceRecords.length} items serviced',
                  Colors.orange,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          const Text(
            'Quick Access',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          quickAction(Icons.garage_outlined, 'My Garage', 1),
          quickAction(Icons.build_outlined, 'Maintenance Records', 2),
          quickAction(Icons.local_gas_station, 'Fuel Records', 3),
          quickAction(Icons.receipt_long, 'Vehicle Expenses', 4),
        ],
      ),
    );
  }

  Widget vehicleCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF173B4A), Color(0xFF145C60)],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'MY VEHICLE',
            style: TextStyle(color: Colors.white70, letterSpacing: 1.5),
          ),
          const SizedBox(height: 12),
          const Icon(
            Icons.directions_car,
            size: 55,
            color: Colors.white,
          ),
          const SizedBox(height: 12),
          Text(
            '$selectedBrand $selectedModel',
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text('$selectedYear • $selectedFuel'),
          const SizedBox(height: 18),
          const Divider(color: Colors.white30),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Current Odometer'),
              Text(
                '$odometer km',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget garagePage() {
    final models = vehicleData[selectedBrand] ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'My Garage',
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text('Select and manage your vehicle details.'),
          const SizedBox(height: 24),

          dropdownField(
            'Vehicle Brand',
            selectedBrand,
            vehicleData.keys.toList(),
                (value) {
              setState(() {
                selectedBrand = value!;
                selectedModel = vehicleData[value]!.first;
              });
            },
          ),

          const SizedBox(height: 16),

          dropdownField(
            'Vehicle Model',
            selectedModel,
            models,
                (value) {
              setState(() {
                selectedModel = value!;
              });
            },
          ),

          const SizedBox(height: 16),

          dropdownField(
            'Fuel Type',
            selectedFuel,
            fuelTypes,
                (value) {
              setState(() {
                selectedFuel = value!;
              });
            },
          ),

          const SizedBox(height: 16),

          const Text('Manufacturing Year'),
          DropdownButtonFormField<int>(
            value: selectedYear,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
            ),
            items: List.generate(
              35,
                  (index) => 2026 - index,
            ).map((year) {
              return DropdownMenuItem(
                value: year,
                child: Text(year.toString()),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                selectedYear = value!;
              });
            },
          ),

          const SizedBox(height: 16),

          const Text('Current Odometer (KM)'),
          TextFormField(
            initialValue: odometer.toString(),
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: 'Enter current kilometres',
            ),
            onChanged: (value) {
              final number = int.tryParse(value);
              if (number != null) {
                odometer = number;
              }
            },
          ),

          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Vehicle profile updated!'),
                  ),
                );
              },
              icon: const Icon(Icons.save),
              label: const Text('Update Vehicle'),
            ),
          ),
        ],
      ),
    );
  }

  Widget maintenancePage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Maintenance Management',
          style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text('Tap an item to add or edit service details.'),
        const SizedBox(height: 20),

        ...maintenanceItems.map((item) {
          final done = serviceRecords.containsKey(item);
          return Card(
            color: const Color(0xFF1C293B),
            child: ListTile(
              isThreeLine: done,
              leading: Icon(
                done ? Icons.check_circle : Icons.settings_outlined,
                color: const Color(0xFF20B8A6),
              ),
              title: Text(item),
              subtitle: Text(serviceSubtitle(item)),
              trailing: const Icon(Icons.edit_outlined, size: 18),
              onTap: () => openServiceEditor(item),
            ),
          );
        }),
      ],
    );
  }

  Widget fuelPage() {
    return simplePage(
      Icons.local_gas_station,
      'Fuel Management',
      'Track petrol, diesel, CNG and EV charging.',
      [
        'Fuel filling records',
        'Fuel quantity and price',
        'Mileage calculation',
        'Monthly fuel expenses',
        'EV charging history',
      ],
    );
  }

  Widget expensesPage() {
    return simplePage(
      Icons.account_balance_wallet,
      'Expense Management',
      'Manage your complete vehicle expenses.',
      [
        'Service expenses',
        'Spare parts expenses',
        'Insurance payments',
        'Tyre replacement costs',
        'Repair expenses',
        'Monthly and yearly reports',
      ],
    );
  }

  Widget simplePage(
      IconData icon,
      String title,
      String description,
      List<String> items,
      ) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Icon(icon, size: 55, color: const Color(0xFF20B8A6)),
        const SizedBox(height: 15),
        Text(
          title,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(description),
        const SizedBox(height: 20),
        ...items.map(
              (item) => Card(
            color: const Color(0xFF1C293B),
            child: ListTile(
              leading: const Icon(
                Icons.check_circle_outline,
                color: Color(0xFF20B8A6),
              ),
              title: Text(item),
            ),
          ),
        ),
      ],
    );
  }

  Widget dropdownField(
      String label,
      String selectedValue,
      List<String> options,
      ValueChanged<String?> onChanged,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: 7),
        DropdownButtonFormField<String>(
          value: selectedValue,
          isExpanded: true,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
          ),
          items: options.map((item) {
            return DropdownMenuItem(
              value: item,
              child: Text(item),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget overviewCard(
      IconData icon,
      String title,
      String value,
      Color color,
      ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1C293B),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text(value, style: TextStyle(color: Colors.grey.shade400)),
        ],
      ),
    );
  }

  Widget quickAction(IconData icon, String title, int page) {
    return Card(
      color: const Color(0xFF1C293B),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF20B8A6)),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          setState(() {
            selectedIndex = page;
          });
        },
      ),
    );
  }
}

/// Bottom sheet used to add / edit the details of one service item.
class ServiceEditSheet extends StatefulWidget {
  final String item;
  final ServiceRecord? existing;
  final int currentOdometer;
  final List<String> typeOptions;
  final int? defaultInterval;
  final String Function(DateTime) formatDate;

  const ServiceEditSheet({
    super.key,
    required this.item,
    required this.existing,
    required this.currentOdometer,
    required this.typeOptions,
    required this.defaultInterval,
    required this.formatDate,
  });

  @override
  State<ServiceEditSheet> createState() => _ServiceEditSheetState();
}

class _ServiceEditSheetState extends State<ServiceEditSheet> {
  late DateTime date;
  late TextEditingController odoController;
  late TextEditingController intervalController;
  late TextEditingController brandController;
  late TextEditingController quantityController;
  late TextEditingController costController;
  late TextEditingController workshopController;
  late TextEditingController notesController;

  String? selectedType;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    final e = widget.existing;

    // Existing values are loaded automatically when the user edits a record.
    date = e?.date ?? DateTime.now();
    odoController = TextEditingController(
      text: (e?.odometer ?? widget.currentOdometer).toString(),
    );
    intervalController = TextEditingController(
      text: (e?.interval ?? widget.defaultInterval)?.toString() ?? '',
    );
    brandController = TextEditingController(text: e?.brand ?? '');
    quantityController = TextEditingController(text: e?.quantity ?? '');
    costController = TextEditingController(
      text: e?.cost == null ? '' : e!.cost!.toStringAsFixed(2),
    );
    workshopController = TextEditingController(text: e?.workshop ?? '');
    notesController = TextEditingController(text: e?.notes ?? '');
    selectedType = e?.type;

    if (selectedType != null && !widget.typeOptions.contains(selectedType)) {
      selectedType = null;
    }
  }

  @override
  void dispose() {
    odoController.dispose();
    intervalController.dispose();
    brandController.dispose();
    quantityController.dispose();
    costController.dispose();
    workshopController.dispose();
    notesController.dispose();
    super.dispose();
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => date = picked);
  }

  String? optionalText(String value) =>
      value.trim().isEmpty ? null : value.trim();

  void save() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.pop(
      context,
      ServiceRecord(
        item: widget.item,
        odometer: int.parse(odoController.text.trim()),
        date: date,
        type: selectedType,
        brand: optionalText(brandController.text),
        quantity: optionalText(quantityController.text),
        cost: costController.text.trim().isEmpty
            ? null
            : double.parse(costController.text.trim()),
        workshop: optionalText(workshopController.text),
        interval: intervalController.text.trim().isEmpty
            ? null
            : int.parse(intervalController.text.trim()),
        notes: optionalText(notesController.text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEngineOil = widget.item == 'Engine Oil';

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.build_circle, color: Color(0xFF20B8A6)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.existing == null
                          ? 'Add ${widget.item} Record'
                          : 'Edit ${widget.item} Record',
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Enter the details of the latest service or replacement.',
                style: TextStyle(color: Colors.grey.shade400),
              ),
              const SizedBox(height: 18),

              if (widget.typeOptions.isNotEmpty) ...[
                DropdownButtonFormField<String>(
                  value: selectedType,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: isEngineOil ? 'Oil grade / type' : 'Type',
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.category_outlined),
                  ),
                  items: widget.typeOptions
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) => setState(() => selectedType = v),
                ),
                const SizedBox(height: 14),
              ],

              TextFormField(
                controller: brandController,
                decoration: InputDecoration(
                  labelText: isEngineOil ? 'Oil brand (e.g. Castrol)' : 'Brand',
                  hintText: isEngineOil ? 'Enter oil manufacturer' : 'Enter brand',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.branding_watermark_outlined),
                ),
              ),
              const SizedBox(height: 14),

              InkWell(
                onTap: pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Date changed / serviced',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(widget.formatDate(date)),
                ),
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: odoController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Odometer when changed (km)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.speed),
                ),
                validator: (v) {
                  final value = int.tryParse(v?.trim() ?? '');
                  if (value == null || value < 0) {
                    return 'Enter a valid odometer reading';
                  }
                  if (value > widget.currentOdometer) {
                    return 'Cannot be greater than current odometer';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),

              if (isEngineOil) ...[
                TextFormField(
                  controller: quantityController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Oil quantity (litres)',
                    hintText: 'Example: 7.0',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.water_drop_outlined),
                  ),
                ),
                const SizedBox(height: 14),
              ],

              TextFormField(
                controller: intervalController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Next service interval (km)',
                  hintText: 'Example: 10000',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.event_repeat),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null;
                  final value = int.tryParse(v.trim());
                  return value == null || value <= 0
                      ? 'Enter a valid interval in kilometres'
                      : null;
                },
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: costController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Service cost (₹)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.currency_rupee),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null;
                  final value = double.tryParse(v.trim());
                  return value == null || value < 0
                      ? 'Enter a valid cost'
                      : null;
                },
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: workshopController,
                decoration: const InputDecoration(
                  labelText: 'Garage / service centre',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.garage_outlined),
                ),
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: notesController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  hintText: 'Invoice number, part number, observations...',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.notes),
                ),
              ),
              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: save,
                      icon: const Icon(Icons.save),
                      label: Text(widget.existing == null ? 'Save Record' : 'Update'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
