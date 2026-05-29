import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bar_widget.dart';
import '../models/cart_item_model.dart';
import '../services/order_service.dart';
import '../services/cart_service.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _selectedDelivery = 0;
  int _currentStep      = 0;
  bool _isPlacingOrder  = false;
  bool _argsLoaded      = false;

  final _nameController   = TextEditingController();
  final _phoneController  = TextEditingController();
  final _postalController = TextEditingController();
  final _streetController = TextEditingController();
  String _selectedCity    = 'Colombo';
  int _selectedPayment    = 0;

  final OrderService _orderService = OrderService();
  final CartService  _cartService  = CartService();

  final List<String> _cities = [
    'Colombo', 'Kandy', 'Galle', 'Negombo',
    'Jaffna', 'Matara', 'Kurunegala',
  ];
  final List<String> _steps = ['ADDRESS', 'SHIPPING', 'PAYMENT'];

  List<CartItemModel> _items = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_argsLoaded) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null) {
        _items = (args['items'] as List<CartItemModel>?) ?? [];
      }
      _argsLoaded = true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _postalController.dispose();
    _streetController.dispose();
    super.dispose();
  }

  // ── Computed values ───────────────────────────────────────────────────────────

  int get _shipping  => _selectedDelivery == 0 ? 350 : 750;
  int get _subtotal  => _items.fold(0, (s, i) => s + i.price * i.quantity);
  int get _total     => _subtotal + _shipping;

  String _fmt(int price) => 'LKR ${price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';

  // ── Validation ────────────────────────────────────────────────────────────────

  bool _validateAddress() {
    if (_nameController.text.trim().isEmpty) {
      _showSnack('Please enter your full name'); return false;
    }
    if (_phoneController.text.trim().isEmpty) {
      _showSnack('Please enter your phone number'); return false;
    }
    if (_streetController.text.trim().isEmpty) {
      _showSnack('Please enter your street address'); return false;
    }
    return true;
  }

  bool _validateShipping() => true;
  bool _validatePayment()  => true;

  void _showSnack(String msg, {bool isError = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: GoogleFonts.jost(fontSize: 13)),
      backgroundColor: isError ? Colors.red.shade700 : AppTheme.primaryGreen,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ));
  }

  // ── Place order ───────────────────────────────────────────────────────────────

  Future<void> _placeOrder() async {
    if (_items.isEmpty) { _showSnack('Your cart is empty'); return; }
    setState(() => _isPlacingOrder = true);
    try {
      final deliveryDetails = {
        'name':         _nameController.text.trim(),
        'phone':        _phoneController.text.trim(),
        'street':       _streetController.text.trim(),
        'city':         _selectedCity,
        'postal':       _postalController.text.trim(),
        'deliveryType': _selectedDelivery == 0 ? 'Standard' : 'Express',
      };
      final paymentMethod =
          _selectedPayment == 0 ? 'Cash on Delivery' : 'Card';

      // FIX: Pass CartItemModel list directly — OrderService handles conversion
      final orderId = await _orderService.placeOrder(
        items:           _items,
        deliveryDetails: deliveryDetails,
        paymentMethod:   paymentMethod,
        subtotal:        _subtotal,
        shippingCost:    _shipping,
      );

      // Clear cart after successful order
      await _cartService.clearCart();

      if (mounted) _showSuccessDialog(orderId);
    } catch (e) {
      if (mounted) _showSnack('Failed to place order. Please try again.');
    } finally {
      if (mounted) setState(() => _isPlacingOrder = false);
    }
  }

  // ── Success dialog ────────────────────────────────────────────────────────────

  void _showSuccessDialog(String orderId) {
    final shortId =
        '#${orderId.substring(0, orderId.length >= 6 ? 6 : orderId.length).toUpperCase()}';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.backgroundWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 64, height: 64,
              decoration: const BoxDecoration(
                  color: AppTheme.primaryGreen, shape: BoxShape.circle),
              child: const Icon(Icons.check, color: Colors.white, size: 32),
            ),
            const SizedBox(height: 20),
            Text('Order Placed!',
                style: GoogleFonts.cormorantGaramond(
                    fontSize: 24, fontWeight: FontWeight.w600,
                    color: AppTheme.textDark)),
            const SizedBox(height: 8),
            Text('Thank you for your purchase.',
                textAlign: TextAlign.center,
                style: GoogleFonts.jost(
                    fontSize: 13, color: AppTheme.textMedium)),
            const SizedBox(height: 6),
            Text(shortId,
                style: GoogleFonts.jost(
                    fontSize: 12, fontWeight: FontWeight.w600,
                    color: AppTheme.primaryGreen, letterSpacing: 1)),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity, height: 48,
              child: ElevatedButton(
                onPressed: () {
                  final nav     = Navigator.of(ctx);
                  final rootNav = Navigator.of(context);
                  nav.pop();
                  rootNav.pushNamedAndRemoveUntil('/home', (r) => false);
                },
                child: Text('BACK TO HOME',
                    style: GoogleFonts.jost(
                        fontSize: 12, fontWeight: FontWeight.w700,
                        letterSpacing: 1.5)),
              ),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () {
                final nav     = Navigator.of(ctx);
                final rootNav = Navigator.of(context);
                nav.pop();
                rootNav.pushNamedAndRemoveUntil(
                    '/profile/orders', (r) => r.isFirst);
              },
              child: Text('VIEW MY ORDERS',
                  style: GoogleFonts.jost(
                      fontSize: 12, color: AppTheme.textMedium,
                      letterSpacing: 1)),
            ),
          ],
        ),
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            const AtelierAppBar(showBack: true),
            _buildStepIndicator(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_currentStep == 0) _buildAddressStep(),
                    if (_currentStep == 1) _buildShippingStep(),
                    if (_currentStep == 2) _buildPaymentStep(),
                    const SizedBox(height: 20),
                    _buildOrderSummaryCard(),
                  ],
                ),
              ),
            ),
            _buildBottomBar(),
          ],
        ),
      ),
    );
  }

  // ── Step indicator ────────────────────────────────────────────────────────────

  Widget _buildStepIndicator() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Row(
        children: List.generate(_steps.length, (i) {
          final isDone   = i < _currentStep;
          final isActive = i == _currentStep;
          final isLast   = i == _steps.length - 1;
          return Expanded(
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      if (i < _currentStep) setState(() => _currentStep = i);
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          height: 3,
                          decoration: BoxDecoration(
                            color: isDone || isActive
                                ? AppTheme.primaryGreen
                                : AppTheme.borderLight,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _steps[i],
                          textAlign: TextAlign.center,
                          style: GoogleFonts.jost(
                            fontSize: 9, letterSpacing: 1.5,
                            fontWeight: isActive
                                ? FontWeight.w700 : FontWeight.w400,
                            color: isActive
                                ? AppTheme.primaryGreen
                                : isDone
                                    ? AppTheme.textMedium
                                    : AppTheme.textLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (!isLast) const SizedBox(width: 6),
              ],
            ),
          );
        }),
      ),
    );
  }

  // ── Address step ──────────────────────────────────────────────────────────────

  Widget _buildAddressStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('DELIVERY ADDRESS'),
        const SizedBox(height: 16),
        _field('Full Name', _nameController, 'e.g. Aruna Perera'),
        const SizedBox(height: 14),
        _field('Phone Number', _phoneController, 'e.g. 077 123 4567',
            type: TextInputType.phone),
        const SizedBox(height: 14),
        _field('Street Address', _streetController, 'No. 45, Flower Road'),
        const SizedBox(height: 14),
        _dropdownField('City', _selectedCity, _cities,
            (v) => setState(() => _selectedCity = v!)),
        const SizedBox(height: 14),
        _field('Postal Code', _postalController, '00100',
            type: TextInputType.number),
      ],
    );
  }

  // ── Shipping step ─────────────────────────────────────────────────────────────

  Widget _buildShippingStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('SHIPPING METHOD'),
        const SizedBox(height: 16),
        _shippingOption(0, 'Standard Delivery', '3–5 Business Days', 'LKR 350'),
        const SizedBox(height: 12),
        _shippingOption(1, 'Express Delivery',  '1–2 Business Days', 'LKR 750'),
      ],
    );
  }

  Widget _shippingOption(int index, String title, String sub, String price) {
    final isSelected = _selectedDelivery == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedDelivery = index),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.backgroundWhite,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? AppTheme.primaryGreen : AppTheme.borderLight,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            _radioCircle(isSelected),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: GoogleFonts.jost(
                          fontSize: 13, fontWeight: FontWeight.w600,
                          color: AppTheme.textDark)),
                  const SizedBox(height: 2),
                  Text(sub,
                      style: GoogleFonts.jost(
                          fontSize: 11, color: AppTheme.textLight)),
                ],
              ),
            ),
            Text(price,
                style: GoogleFonts.jost(
                    fontSize: 13, fontWeight: FontWeight.w600,
                    color: AppTheme.primaryGreen)),
          ],
        ),
      ),
    );
  }

  // ── Payment step ──────────────────────────────────────────────────────────────

  Widget _buildPaymentStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('PAYMENT METHOD'),
        const SizedBox(height: 16),
        _paymentOption(0, 'Cash on Delivery',   Icons.money_outlined),
        const SizedBox(height: 12),
        _paymentOption(1, 'Credit / Debit Card', Icons.credit_card_outlined),
      ],
    );
  }

  Widget _paymentOption(int index, String label, IconData icon) {
    final isSelected = _selectedPayment == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedPayment = index),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.backgroundWhite,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? AppTheme.primaryGreen : AppTheme.borderLight,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            _radioCircle(isSelected),
            const SizedBox(width: 12),
            Icon(icon, size: 18, color: AppTheme.textMedium),
            const SizedBox(width: 8),
            Text(label,
                style: GoogleFonts.jost(
                    fontSize: 13, fontWeight: FontWeight.w500,
                    color: AppTheme.textDark)),
          ],
        ),
      ),
    );
  }

  Widget _radioCircle(bool isSelected) {
    return Container(
      width: 20, height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? AppTheme.primaryGreen : AppTheme.borderLight,
          width: 2,
        ),
        color: isSelected ? AppTheme.primaryGreen : Colors.transparent,
      ),
      child: isSelected
          ? const Icon(Icons.check, size: 12, color: Colors.white)
          : null,
    );
  }

  // ── Order summary ─────────────────────────────────────────────────────────────

  Widget _buildOrderSummaryCard() {
    final extraItems = _items.length > 2 ? _items.length - 2 : 0;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.backgroundWhite,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ORDER SUMMARY',
              style: GoogleFonts.jost(
                  fontSize: 10, fontWeight: FontWeight.w600,
                  letterSpacing: 2, color: AppTheme.textDark)),
          const SizedBox(height: 12),
          if (_items.isNotEmpty) ...[
            ..._items.take(2).map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text('${item.name} (×${item.quantity})',
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.jost(
                                fontSize: 12, color: AppTheme.textMedium)),
                      ),
                      const SizedBox(width: 8),
                      Text(_fmt(item.price * item.quantity),
                          style: GoogleFonts.jost(
                              fontSize: 12, color: AppTheme.textMedium)),
                    ],
                  ),
                )),
            if (extraItems > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  '+ $extraItems more item${extraItems > 1 ? 's' : ''}',
                  style: GoogleFonts.jost(
                      fontSize: 11, color: AppTheme.textLight),
                ),
              ),
          ],
          const Divider(color: AppTheme.borderLight, height: 20),
          _summaryRow('Subtotal', _fmt(_subtotal)),
          const SizedBox(height: 6),
          _summaryRow('Shipping', _fmt(_shipping)),
          const Divider(color: AppTheme.borderLight, height: 16),
          _summaryRow('Total', _fmt(_total), isBold: true),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: GoogleFonts.jost(
                fontSize: 13, color: AppTheme.textMedium,
                fontWeight: isBold ? FontWeight.w600 : FontWeight.w400)),
        Text(value,
            style: GoogleFonts.jost(
                fontSize: 13,
                fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
                color: isBold ? AppTheme.textDark : AppTheme.textMedium)),
      ],
    );
  }

  // ── Bottom bar ────────────────────────────────────────────────────────────────

  Widget _buildBottomBar() {
    final isLastStep = _currentStep == _steps.length - 1;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      decoration: BoxDecoration(
        color: AppTheme.backgroundWhite,
        border: Border(top: BorderSide(color: AppTheme.borderLight)),
      ),
      child: SizedBox(
        width: double.infinity, height: 52,
        child: ElevatedButton(
          onPressed: _isPlacingOrder ? null : _onContinue,
          child: _isPlacingOrder
              ? const SizedBox(
                  width: 20, height: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white))
              : Text(isLastStep ? 'PLACE ORDER' : 'CONTINUE',
                  style: GoogleFonts.jost(
                      fontSize: 13, fontWeight: FontWeight.w700,
                      letterSpacing: 2)),
        ),
      ),
    );
  }

  void _onContinue() {
    final isLastStep = _currentStep == _steps.length - 1;
    if (isLastStep) { _placeOrder(); return; }
    bool valid = true;
    if (_currentStep == 0) valid = _validateAddress();
    if (_currentStep == 1) valid = _validateShipping();
    if (_currentStep == 2) valid = _validatePayment();
    if (valid) setState(() => _currentStep++);
  }

  // ── Helpers ───────────────────────────────────────────────────────────────────

  Widget _sectionTitle(String text) => Text(text,
      style: GoogleFonts.jost(
          fontSize: 11, fontWeight: FontWeight.w600,
          letterSpacing: 2, color: AppTheme.textDark));

  Widget _field(String label, TextEditingController ctrl, String hint,
      {TextInputType? type}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: GoogleFonts.jost(
                fontSize: 10, fontWeight: FontWeight.w600,
                letterSpacing: 1.5, color: AppTheme.textMedium)),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          keyboardType: type,
          decoration: InputDecoration(hintText: hint),
        ),
      ],
    );
  }

  Widget _dropdownField(String label, String value, List<String> items,
      ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: GoogleFonts.jost(
                fontSize: 10, fontWeight: FontWeight.w600,
                letterSpacing: 1.5, color: AppTheme.textMedium)),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: value,
          onChanged: onChanged,
          items: items
              .map((c) => DropdownMenuItem(value: c, child: Text(c)))
              .toList(),
          style: GoogleFonts.jost(fontSize: 13, color: AppTheme.textDark),
          decoration: InputDecoration(
            hintText: 'Select city',
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AppTheme.borderLight),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AppTheme.borderLight),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(
                  color: AppTheme.primaryGreen, width: 1.5),
            ),
            filled: true,
            fillColor: AppTheme.backgroundWhite,
          ),
        ),
      ],
    );
  }
}
