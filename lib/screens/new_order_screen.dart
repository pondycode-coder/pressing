import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../core/localization/app_localizations.dart';
import '../models/customer.dart';
import '../models/service.dart';
import '../models/order.dart';
import '../models/order_item.dart';
import '../providers/service_provider.dart';
import '../providers/customer_provider.dart';
import '../providers/order_provider.dart';
import '../widgets/service_picker_tile.dart';
import '../widgets/line_item_card.dart';
import '../core/database/database_service.dart';
import 'customer_detail_screen.dart';
import 'receipt_screen.dart';

class NewOrderScreen extends ConsumerStatefulWidget {
  const NewOrderScreen({super.key});

  @override
  ConsumerState<NewOrderScreen> createState() => _NewOrderScreenState();
}

class _NewOrderScreenState extends ConsumerState<NewOrderScreen> {
  Customer? _selectedCustomer;
  final List<LineItem> _lineItems = [];
  final _cashCtrl = TextEditingController();
  final _mmPhoneCtrl = TextEditingController();
  final _mmRefCtrl = TextEditingController();
  bool _showServicePicker = false;
  DateTime _pickupDate = DateTime.now().add(const Duration(days: 3));
  String _paymentMethod = 'cash';
  String _mmProvider = 'mtn'; // mtn, orange, wave

  double get _total => _lineItems.fold(0.0, (sum, item) => sum + item.subtotal);

  @override
  void initState() {
    super.initState();
    _cashCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _cashCtrl.dispose();
    _mmPhoneCtrl.dispose();
    _mmRefCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final servicesAsync = ref.watch(servicesNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(context.tr('Nouvelle commande')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text(_selectedCustomer?.name ??
                  context.tr('Aucun client sélectionné')),
              subtitle: Text(_selectedCustomer?.phone ?? ''),
              trailing: const Icon(Icons.search),
              onTap: () => _showCustomerPicker(context),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.calendar_today),
              title: Text(
                  '${context.tr('Livraison prévue')}: ${DateFormat('dd/MM/yyyy').format(_pickupDate)}'),
              trailing: const Icon(Icons.edit),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _pickupDate,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 90)),
                  locale: Localizations.localeOf(context),
                );
                if (picked != null) {
                  setState(() => _pickupDate = picked);
                }
              },
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(context.tr('Articles'),
                  style: Theme.of(context).textTheme.titleMedium),
              TextButton.icon(
                icon: Icon(_showServicePicker ? Icons.expand_less : Icons.expand_more),
                label: Text(context.tr('Ajouter un produit')),
                onPressed: () =>
                    setState(() => _showServicePicker = !_showServicePicker),
              ),
            ],
          ),
          if (_showServicePicker)
            servicesAsync.when(
              data: (services) {
                final grouped = <String, List<Service>>{};
                for (final s in services) {
                  grouped.putIfAbsent(s.category, () => []).add(s);
                }
                return SizedBox(
                  height: 300,
                  child: ListView(
                    children: grouped.entries.map((entry) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(left: 8, top: 8),
                            child: Text(entry.key,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 13)),
                          ),
                          ...entry.value.map((s) => ServicePickerTile(
                                service: s,
                                selected:
                                    _lineItems.any((l) => l.service.id == s.id),
                                onTap: () {
                                  setState(() {
                                    final existing = _lineItems
                                        .where((l) => l.service.id == s.id)
                                        .firstOrNull;
                                    if (existing != null) {
                                      existing.quantity++;
                                    } else {
                                      _lineItems.add(LineItem(service: s));
                                    }
                                  });
                                },
                              )),
                        ],
                      );
                    }).toList(),
                  ),
                );
              },
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('${context.tr('Erreur')}: $e'),
            ),
          ..._lineItems.map((item) => LineItemCard(
                item: item,
                onIncrement: () => setState(() => item.quantity++),
                onDecrement: () => setState(() {
                  if (item.quantity > 1) {
                    item.quantity--;
                  } else {
                    _lineItems.remove(item);
                  }
                }),
                onRemove: () => setState(() => _lineItems.remove(item)),
              )),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(context.tr('Total'),
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text('${_total.toStringAsFixed(2)}F',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (_paymentMethod == 'cash')
            TextField(
              controller: _cashCtrl,
              decoration: InputDecoration(
                labelText: context.tr('Montant reçu (F)'),
                prefixIcon: const Icon(Icons.monetization_on),
                border: const OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
          if (_paymentMethod == 'cash' && _cashCtrl.text.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                '${context.tr('Monnaie à rendre')}: ${((double.tryParse(_cashCtrl.text) ?? 0) - _total).toStringAsFixed(2)}F',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: (double.tryParse(_cashCtrl.text) ?? 0) >= _total
                      ? Colors.green
                      : Colors.red,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(context.tr('Méthode de paiement'),
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: RadioListTile<String>(
                    title: Text(context.tr('Espèces')),
                    value: 'cash',
                    groupValue: _paymentMethod,
                    onChanged: (String? value) {
                      setState(() => _paymentMethod = value!);
                    },
                  ),
                ),
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('Mobile Money'),
                    value: 'mobile',
                    groupValue: _paymentMethod,
                    onChanged: (String? value) {
                      setState(() => _paymentMethod = value!);
                    },
                  ),
                ),
              ],
            ),
            if (_paymentMethod == 'mobile') ...[
              const SizedBox(height: 8),
              Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.tr('Opérateur Mobile Money'),
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 13)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          ChoiceChip(
                            label: const Text('MTN MoMo'),
                            selected: _mmProvider == 'mtn',
                            onSelected: (_) =>
                                setState(() => _mmProvider = 'mtn'),
                            selectedColor: Colors.yellow.shade300,
                          ),
                          ChoiceChip(
                            label: const Text('Orange Money'),
                            selected: _mmProvider == 'orange',
                            onSelected: (_) =>
                                setState(() => _mmProvider = 'orange'),
                            selectedColor: Colors.orange.shade200,
                          ),
                          ChoiceChip(
                            label: const Text('Wave'),
                            selected: _mmProvider == 'wave',
                            onSelected: (_) =>
                                setState(() => _mmProvider = 'wave'),
                            selectedColor: Colors.blue.shade200,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _mmPhoneCtrl,
                        decoration: InputDecoration(
                          labelText: context.tr('Numéro Mobile Money (+237)'),
                          prefixIcon: const Icon(Icons.phone),
                          border: const OutlineInputBorder(),
                          hintText: '6XX XXX XXX',
                        ),
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _mmRefCtrl,
                        decoration: InputDecoration(
                          labelText: context.tr('Référence transaction'),
                          prefixIcon: const Icon(Icons.confirmation_number),
                          border: const OutlineInputBorder(),
                          hintText: 'Ex: MM123456789',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _lineItems.isNotEmpty
                ? () => _createOrder(context)
                : null,
            icon: const Icon(Icons.receipt_long),
            label: Text(context.tr('Créer la commande et imprimer le reçu')),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.all(16),
            ),
          ),
        ],
      ),
    );
  }

  void _showCustomerPicker(BuildContext context) {
    final searchCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            final customersAsync = ref.watch(customersNotifierProvider);
            return AlertDialog(
              title: Text(context.tr('Sélectionner un client')),
              content: SizedBox(
                width: double.maxFinite,
                height: 400,
                child: Column(
                  children: [
                    TextField(
                      controller: searchCtrl,
                      decoration: InputDecoration(
                        hintText: context.tr('Rechercher par nom ou téléphone'),
                        prefixIcon: const Icon(Icons.search),
                        border: const OutlineInputBorder(),
                      ),
                      onChanged: (_) => setDialogState(() {}),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: customersAsync.when(
                        data: (customers) {
                          final query = searchCtrl.text.toLowerCase();
                          final filtered = query.isEmpty
                              ? customers
                              : customers
                                  .where((c) =>
                                      c.name.toLowerCase().contains(query) ||
                                      c.phone.contains(query))
                                  .toList();
                          if (filtered.isEmpty) {
                            return Center(
                                child: Text(context.tr('Aucun client trouvé')));
                          }
                          return ListView.builder(
                            itemCount: filtered.length,
                            itemBuilder: (_, i) {
                              final c = filtered[i];
                              return ListTile(
                                leading: CircleAvatar(
                                    child: Text(
                                        c.name[0].toUpperCase())),
                                title: Text(c.name),
                                subtitle: Text(c.phone),
                                onTap: () {
                                  Navigator.pop(ctx);
                                  setState(
                                      () => _selectedCustomer = c);
                                },
                                trailing: TextButton(
                                  onPressed: () {
                                    Navigator.pop(ctx);
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            CustomerDetailScreen(
                                                customerId: c.id!),
                                      ),
                                    );
                                  },
                                  child: Text(context.tr('Détails'),
                                      style: const TextStyle(fontSize: 12)),
                                ),
                              );
                            },
                          );
                        },
                        loading: () => const Center(
                            child: CircularProgressIndicator()),
                        error: (e, _) =>
                            Text('${context.tr('Erreur')}: $e'),
                      ),
                    ),
                    const Divider(),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _createNewCustomer(context);
                      },
                      icon: const Icon(Icons.person_add, size: 18),
                      label: Text(context.tr('Nouveau client')),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _createNewCustomer(BuildContext context) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.tr('Nouveau client')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: nameCtrl,
                decoration: InputDecoration(labelText: context.tr('Nom')),
                textCapitalization: TextCapitalization.words),
            TextField(
                controller: phoneCtrl,
                decoration:
                    InputDecoration(labelText: context.tr('Téléphone')),
                keyboardType: TextInputType.phone),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(context.tr('Annuler'))),
          FilledButton(
            onPressed: () async {
              if (nameCtrl.text.isEmpty) return;
              final customer = Customer(
                name: nameCtrl.text,
                phone: phoneCtrl.text,
              );
              final id = await DatabaseService.insertCustomer(customer);
              ref.read(customersNotifierProvider.notifier).refresh();
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              setState(() => _selectedCustomer =
                  Customer(id: id, name: nameCtrl.text, phone: phoneCtrl.text));
            },
            child: Text(context.tr('Enregistrer')),
          ),
        ],
      ),
    );
  }

  Future<void> _createOrder(BuildContext context) async {
    final cashReceived = double.tryParse(_cashCtrl.text) ?? 0;
    final isMobile = _paymentMethod == 'mobile';
    if (!isMobile && cashReceived < _total) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(context.tr('Le montant reçu est insuffisant')),
            backgroundColor: Colors.red),
      );
      return;
    }
    if (isMobile && _mmPhoneCtrl.text.trim().length < 9) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(context.tr('Entrez un numéro Mobile Money valide')),
            backgroundColor: Colors.red),
      );
      return;
    }
    final double change = isMobile ? 0.0 : cashReceived - _total;
    final paymentMethod = isMobile ? 'mobile_$_mmProvider' : 'cash';
    final order = Order(
      customerId: _selectedCustomer?.id ?? 0,
      customerName: _selectedCustomer?.name ?? context.tr('Client au comptoir'),
      total: _total,
      cashReceived: isMobile ? _total : cashReceived,
      changeGiven: change,
      pickupDate: _pickupDate,
      paymentMethod: paymentMethod,
      paymentReference:
          isMobile && _mmRefCtrl.text.trim().isNotEmpty ? _mmRefCtrl.text.trim() : null,
      customerPhone: isMobile ? _mmPhoneCtrl.text.trim() : _selectedCustomer?.phone,
    );
    final items = _lineItems
        .map((l) => OrderItem(
              orderId: 0,
              serviceId: l.service.id!,
              serviceName: l.service.name,
              unitPrice: l.service.price,
              quantity: l.quantity,
            ))
        .toList();

    final notifier = ref.read(ordersNotifierProvider.notifier);
    final createdOrder = await notifier.createOrder(order, items);
    if (!context.mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ReceiptScreen(order: createdOrder, items: items),
      ),
    );
  }
}
