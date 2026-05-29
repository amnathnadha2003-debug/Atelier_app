import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_bar_widget.dart';

class AddressesScreen extends StatefulWidget {
  const AddressesScreen({super.key});
  @override
  State<AddressesScreen> createState() => _AddressesScreenState();
}

class _AddressesScreenState extends State<AddressesScreen> {
  int _selected = 0;
  final List<Map<String, String>> _addresses = [
    {'label':'HOME','name':'Aruna Sterling','street':'No. 45, Flower Road',
      'city':'Colombo 03','postal':'00300','phone':'077 123 4567'},
    {'label':'OFFICE','name':'Aruna Sterling','street':'Level 12, World Trade Centre',
      'city':'Colombo 01','postal':'00100','phone':'011 234 5678'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(child: Column(children: [
        const AtelierAppBar(showBack: true),
        Expanded(child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Addresses', style: GoogleFonts.cormorantGaramond(
                fontSize: 28, fontWeight: FontWeight.w600, color: AppTheme.primaryGreen)),
            Text('Manage your delivery addresses', style: GoogleFonts.jost(
                fontSize: 13, color: AppTheme.textMedium)),
            const SizedBox(height: 24),

            ...List.generate(_addresses.length, (i) {
              final a = _addresses[i];
              final isSel = _selected == i;
              return GestureDetector(
                onTap: () => setState(() => _selected = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                      color: AppTheme.backgroundWhite,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: isSel ? AppTheme.primaryGreen : AppTheme.borderLight,
                          width: isSel ? 1.5 : 1)),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(
                      width: 38, height: 38,
                      decoration: BoxDecoration(
                          color: isSel ? AppTheme.primaryGreen.withOpacity(0.1)
                              : AppTheme.backgroundLight,
                          borderRadius: BorderRadius.circular(8)),
                      child: Icon(Icons.home_outlined, size: 18,
                          color: isSel ? AppTheme.primaryGreen : AppTheme.textMedium),
                    ),
                    const SizedBox(width: 14),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                              color: isSel ? AppTheme.primaryGreen : AppTheme.backgroundLight,
                              borderRadius: BorderRadius.circular(4)),
                          child: Text(a['label']!, style: GoogleFonts.jost(
                              fontSize: 9, fontWeight: FontWeight.w700,
                              letterSpacing: 1, color: isSel ? Colors.white : AppTheme.textMedium)),
                        ),
                        if (isSel) ...[
                          const SizedBox(width: 6),
                          Text('DEFAULT', style: GoogleFonts.jost(
                              fontSize: 9, color: AppTheme.primaryGreen, fontWeight: FontWeight.w600)),
                        ],
                      ]),
                      const SizedBox(height: 6),
                      Text(a['name']!, style: GoogleFonts.jost(
                          fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textDark)),
                      const SizedBox(height: 2),
                      Text('${a['street']}, ${a['city']} ${a['postal']}',
                          style: GoogleFonts.jost(fontSize: 13, color: AppTheme.textMedium)),
                      Text(a['phone']!, style: GoogleFonts.jost(
                          fontSize: 12, color: AppTheme.textLight)),
                    ])),
                    Column(children: [
                      IconButton(onPressed: () {}, icon: const Icon(Icons.edit_outlined,
                          size: 16, color: AppTheme.textMedium), padding: EdgeInsets.zero,
                          constraints: const BoxConstraints()),
                    ]),
                  ]),
                ),
              );
            }),

            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity, height: 52,
              child: OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.add, size: 18),
                label: const Text('ADD NEW ADDRESS'),
              ),
            ),
          ]),
        )),
      ])),
    );
  }
}
