import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'models/country_data.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const GlobalTopUpApp());
}

class GlobalTopUpApp extends StatelessWidget {
  const GlobalTopUpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GlobalTopUp',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  double _walletBalanceUsd = 50.0;
  bool _hideBalance = false;

  CountryInfo _selectedCountry = kCountries.first;
  late OperatorInfo _selectedOperator = kCountries.first.operators.first;
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _amountController = TextEditingController(text: '100');

  final List<TransactionRecord> _history = [
    const TransactionRecord(
      id: 'TXN-1002',
      countryFlag: '🇧🇩',
      operatorName: 'Grameenphone',
      phone: '+8801712345678',
      localAmountText: '৳100 BDT',
      usdCost: 0.83,
      timeLabel: 'আজ, 09:42 AM',
    ),
    const TransactionRecord(
      id: 'TXN-1001',
      countryFlag: '🇲🇾',
      operatorName: 'Maxis',
      phone: '+60123456789',
      localAmountText: 'RM20 MYR',
      usdCost: 4.44,
      timeLabel: 'গতকাল, 06:15 PM',
    ),
  ];

  final List<SupportTicket> _tickets = [
    SupportTicket(
      id: 'TKT-201',
      subject: 'GP ৳200 রিচার্জ পেন্ডিং আছে',
      status: 'open',
      createdAt: '১০ মিনিট আগে',
      messages: [
        const TicketMessage(
          sender: 'আপনি',
          text: 'আমার ওয়ালেট থেকে \$1.67 কেটেছে কিন্তু এখনো রিচার্জ ঢুকেনি।',
          time: '১০ মিনিট আগে',
        ),
      ],
    ),
    SupportTicket(
      id: 'TKT-202',
      subject: 'KYC ভেরিফিকেশন স্ট্যাটাস',
      status: 'resolved',
      createdAt: 'গতকাল',
      messages: [
        const TicketMessage(
          sender: 'আপনি',
          text: 'আমার KYC কবে অ্যাপ্রুভ হবে?',
          time: 'গতকাল',
        ),
        const TicketMessage(
          sender: 'সাপোর্ট টিম',
          text: 'আপনার KYC সফলভাবে ভেরিফাই করা হয়েছে।',
          time: 'গতকাল',
        ),
      ],
    ),
  ];

  String _fmt(double value) => NumberFormat('#,##0.##').format(value);

  void _selectCountry(CountryInfo country) {
    setState(() {
      _selectedCountry = country;
      _selectedOperator = country.operators.first;
      _amountController.text = country.quickAmounts[1].toInt().toString();
    });
  }

  void _pickPackage(CountryInfo country, PackageItem pkg) {
    final op = country.operators.firstWhere(
      (o) => o.name == pkg.operatorName,
      orElse: () => country.operators.first,
    );
    setState(() {
      _selectedCountry = country;
      _selectedOperator = op;
      _amountController.text = pkg.amount.toInt().toString();
      _currentIndex = 0;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${pkg.operatorName} — ${pkg.title} সিলেক্ট করা হয়েছে'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _openConfirmSheet() {
    final rawPhone = _phoneController.text.trim();
    final amount = double.tryParse(_amountController.text.trim()) ?? 0;

    if (rawPhone.length < 7) {
      _showSnack('অনুগ্রহ করে সঠিক মোবাইল নম্বর লিখুন');
      return;
    }
    if (amount <= 0) {
      _showSnack('সঠিক রিচার্জ পরিমাণ লিখুন');
      return;
    }

    final usdCost = amount / _selectedCountry.ratePerUsd;
    if (usdCost > _walletBalanceUsd) {
      _showSnack('ওয়ালেটে পর্যাপ্ত ব্যালেন্স নেই! অনুগ্রহ করে ব্যালেন্স যোগ করুন');
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'রিচার্জ নিশ্চিত করুন',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 14),
              _summaryRow('দেশ', '${_selectedCountry.flag} ${_selectedCountry.name}'),
              _summaryRow('অপারেটর', _selectedOperator.name),
              _summaryRow('মোবাইল নম্বর', '${_selectedCountry.dialCode}$rawPhone'),
              _summaryRow(
                'রিচার্জ পরিমাণ',
                '${_selectedCountry.symbol}${_fmt(amount)} ${_selectedCountry.currency}',
              ),
              const Divider(height: 24),
              _summaryRow('মোট খরচ (USD)', '\$${usdCost.toStringAsFixed(2)}', bold: true),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    setState(() {
                      _walletBalanceUsd -= usdCost;
                      _history.insert(
                        0,
                        TransactionRecord(
                          id: 'TXN-${1001 + _history.length}',
                          countryFlag: _selectedCountry.flag,
                          operatorName: _selectedOperator.name,
                          phone: '${_selectedCountry.dialCode}$rawPhone',
                          localAmountText:
                              '${_selectedCountry.symbol}${_fmt(amount)} ${_selectedCountry.currency}',
                          usdCost: usdCost,
                          timeLabel: 'এইমাত্র',
                        ),
                      );
                      _phoneController.clear();
                    });
                    _showSnack('রিচার্জ সফল হয়েছে! 🎉');
                  },
                  child: const Text('কনফার্ম ও রিচার্জ করুন'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _summaryRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
              fontSize: bold ? 16 : 14,
              color: bold ? AppTheme.primary : AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildHomeTab(),
      _buildPackagesTab(),
      _buildHistoryTab(),
      _buildWalletTab(),
      _buildSupportTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primary, AppTheme.primaryLight],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: const Text(
                'G',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Text('GlobalTopUp'),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => setState(() => _currentIndex = 4),
            icon: const Icon(Icons.support_agent_rounded),
          ),
        ],
      ),
      body: SafeArea(child: pages[_currentIndex]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        backgroundColor: Colors.white,
        indicatorColor: AppTheme.primary.withOpacity(0.12),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.bolt_outlined),
            selectedIcon: Icon(Icons.bolt_rounded, color: AppTheme.primary),
            label: 'রিচার্জ',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_offer_outlined),
            selectedIcon: Icon(Icons.local_offer_rounded, color: AppTheme.primary),
            label: 'প্যাকেজ',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded, color: AppTheme.primary),
            label: 'হিস্ট্রি',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet_rounded, color: AppTheme.primary),
            label: 'ওয়ালেট',
          ),
          NavigationDestination(
            icon: Icon(Icons.support_agent_outlined),
            selectedIcon: Icon(Icons.support_agent_rounded, color: AppTheme.primary),
            label: 'সাপোর্ট',
          ),
        ],
      ),
    );
  }

  Widget _buildHomeTab() {
    final amountVal = double.tryParse(_amountController.text.trim()) ?? 0;
    final usdCost = amountVal / _selectedCountry.ratePerUsd;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Premium Gradient Wallet Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F766E), Color(0xFF115E59), Color(0xFF134E4A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primary.withOpacity(0.28),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'মোট ওয়ালেট ব্যালেন্স',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    GestureDetector(
                      onTap: () => setState(() => _hideBalance = !_hideBalance),
                      child: Icon(
                        _hideBalance ? Icons.visibility_off : Icons.visibility,
                        color: Colors.white70,
                        size: 20,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  _hideBalance ? '••••••' : '\$${_walletBalanceUsd.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _quickActionPill(
                      icon: Icons.add_rounded,
                      label: 'অ্যাড মানি',
                      onTap: () => setState(() => _currentIndex = 3),
                    ),
                    const SizedBox(width: 10),
                    _quickActionPill(
                      icon: Icons.local_offer_outlined,
                      label: 'অফার দেখুন',
                      onTap: () => setState(() => _currentIndex = 1),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),
          const Text(
            '১. দেশ নির্বাচন করুন',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 82,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: kCountries.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, i) {
                final c = kCountries[i];
                final active = c.code == _selectedCountry.code;
                return GestureDetector(
                  onTap: () => _selectCountry(c),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 104,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: active ? AppTheme.primary.withOpacity(0.1) : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: active ? AppTheme.primary : AppTheme.border,
                        width: active ? 1.8 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(c.flag, style: const TextStyle(fontSize: 22)),
                        const SizedBox(height: 2),
                        Text(
                          c.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 20),
          const Text(
            '২. অপারেটর নির্বাচন করুন',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _selectedCountry.operators.map((op) {
              final active = op.name == _selectedOperator.name;
              return ChoiceChip(
                selected: active,
                showCheckmark: false,
                avatar: CircleAvatar(radius: 5, backgroundColor: op.color),
                label: Text(op.name),
                selectedColor: AppTheme.primary.withOpacity(0.12),
                side: BorderSide(
                  color: active ? AppTheme.primary : AppTheme.border,
                ),
                onSelected: (_) => setState(() => _selectedOperator = op),
              );
            }).toList(),
          ),

          const SizedBox(height: 20),
          const Text(
            '৩. মোবাইল নম্বর',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              prefixIcon: Container(
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: const BoxDecoration(
                  border: Border(right: BorderSide(color: AppTheme.border)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _selectedCountry.dialCode,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              hintText: _selectedCountry.phoneHint,
            ),
          ),

          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '৪. রিচার্জ পরিমাণ',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
              Text(
                '1 USD ≈ ${_fmt(_selectedCountry.ratePerUsd)} ${_selectedCountry.currency}',
                style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _selectedCountry.quickAmounts.map((amt) {
              final active = amountVal == amt;
              return GestureDetector(
                onTap: () => setState(() => _amountController.text = amt.toInt().toString()),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(
                    color: active ? AppTheme.primary : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: active ? AppTheme.primary : AppTheme.border,
                    ),
                  ),
                  child: Text(
                    '${_selectedCountry.symbol}${_fmt(amt)}',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: active ? Colors.white : AppTheme.textPrimary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              prefixText: '${_selectedCountry.symbol} ',
              hintText: 'অন্য পরিমাণ লিখুন',
            ),
          ),

          const SizedBox(height: 22),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'সর্বমোট খরচ',
                        style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                      ),
                      Text(
                        '\$${usdCost.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primary,
                        ),
                      ),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: _openConfirmSheet,
                    icon: const Icon(Icons.send_rounded, size: 18),
                    label: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6),
                      child: Text('রিচার্জ করুন'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickActionPill({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.16),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPackagesTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'জনপ্রিয় ডেটা ও কম্বো প্যাকেজ',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          '${_selectedCountry.flag} ${_selectedCountry.name} — যেকোনো প্যাকেজ বেছে নিন',
          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
        ),
        const SizedBox(height: 14),
        ..._selectedCountry.packages.map((pkg) {
          final usd = (pkg.amount / _selectedCountry.ratePerUsd).toStringAsFixed(2);
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                title: Text(
                  pkg.title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text('${pkg.operatorName} • মেয়াদ: ${pkg.validity}'),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${_selectedCountry.symbol}${_fmt(pkg.amount)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: AppTheme.primary,
                      ),
                    ),
                    Text('≈ \$$usd', style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                  ],
                ),
                onTap: () => _pickPackage(_selectedCountry, pkg),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildHistoryTab() {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _history.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final item = _history[i];
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppTheme.success.withOpacity(0.12),
              child: Text(item.countryFlag, style: const TextStyle(fontSize: 18)),
            ),
            title: Text(
              '${item.operatorName} • ${item.phone}',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            subtitle: Text('${item.id} • ${item.timeLabel}'),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(item.localAmountText, style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(
                  'সফল (\$${item.usdCost.toStringAsFixed(2)})',
                  style: const TextStyle(color: AppTheme.success, fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildWalletTab() {
    final methods = ['bKash', 'Nagad', "Touch 'n Go", 'Card / PayNow'];
    final amounts = [10.0, 25.0, 50.0, 100.0];
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ওয়ালেটে ব্যালেন্স যোগ করুন',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          const Text(
            'ডেমো টেস্টের জন্য যেকোনো পরিমাণ যোগ করুন',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: methods
                .map((m) => Chip(
                      label: Text(m),
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: AppTheme.border),
                    ))
                .toList(),
          ),
          const SizedBox(height: 20),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 2.3,
            children: amounts.map((amt) {
              return OutlinedButton(
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  side: const BorderSide(color: AppTheme.primary),
                ),
                onPressed: () {
                  setState(() => _walletBalanceUsd += amt);
                  _showSnack('ওয়ালেটে \$${amt.toStringAsFixed(0)} যোগ করা হয়েছে!');
                },
                child: Text(
                  '+\$${amt.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primary,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  String _statusLabel(String status) {
    if (status == 'resolved') return 'সমাধান';
    if (status == 'in_progress') return 'প্রসেসিং';
    return 'ওপেন';
  }

  Color _statusColor(String status) {
    if (status == 'resolved') return AppTheme.success;
    if (status == 'in_progress') return AppTheme.primary;
    return Colors.orange.shade700;
  }

  Widget _buildSupportTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'সাপোর্ট ও টিকিটিং',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                Text(
                  'যেকোনো রিচার্জ বা KYC সমস্যার জন্য টিকিট করুন',
                  style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                ),
              ],
            ),
            ElevatedButton.icon(
              onPressed: _openNewTicketSheet,
              icon: const Icon(Icons.add, size: 16),
              label: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Text('নতুন টিকিট', style: TextStyle(fontSize: 12)),
              ),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ..._tickets.map((t) {
          final color = _statusColor(t.status);
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: CircleAvatar(
                  backgroundColor: color.withOpacity(0.12),
                  child: Icon(Icons.confirmation_number_outlined, color: color, size: 20),
                ),
                title: Text(t.subject, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                subtitle: Text('${t.id} • ${t.createdAt}'),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: color),
                  ),
                  child: Text(
                    _statusLabel(t.status),
                    style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700),
                  ),
                ),
                onTap: () => _openTicketDetailSheet(t),
              ),
            ),
          );
        }),
      ],
    );
  }

  void _openNewTicketSheet() {
    final subjectCtrl = TextEditingController();
    final msgCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'নতুন সাপোর্ট টিকিট তৈরি করুন',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: subjectCtrl,
                decoration: const InputDecoration(hintText: 'সমস্যার বিষয় (যেমন: রিচার্জ পেন্ডিং)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: msgCtrl,
                maxLines: 3,
                decoration: const InputDecoration(hintText: 'বিস্তারিত লিখুন...'),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (subjectCtrl.text.trim().isEmpty || msgCtrl.text.trim().isEmpty) {
                      return;
                    }
                    setState(() {
                      _tickets.insert(
                        0,
                        SupportTicket(
                          id: 'TKT-${201 + _tickets.length}',
                          subject: subjectCtrl.text.trim(),
                          status: 'open',
                          createdAt: 'এইমাত্র',
                          messages: [
                            TicketMessage(
                              sender: 'আপনি',
                              text: msgCtrl.text.trim(),
                              time: 'এইমাত্র',
                            ),
                          ],
                        ),
                      );
                    });
                    Navigator.pop(ctx);
                    _showSnack('সাপোর্ট টিকিট সফলভাবে তৈরি হয়েছে!');
                  },
                  child: const Text('টিকিট জমা দিন'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openTicketDetailSheet(SupportTicket ticket) {
    final replyCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ticket.subject,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    '${ticket.id} • ${_statusLabel(ticket.status)}',
                    style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                  ),
                  const Divider(height: 20),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 220),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: ticket.messages.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final m = ticket.messages[i];
                        return Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppTheme.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${m.sender} • ${m.time}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.primary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(m.text, style: const TextStyle(fontSize: 13)),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: replyCtrl,
                          decoration: const InputDecoration(hintText: 'রিপ্লাই লিখুন...'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: () {
                          final txt = replyCtrl.text.trim();
                          if (txt.isEmpty) return;
                          setModalState(() {
                            ticket.messages.add(
                              TicketMessage(sender: 'আপনি', text: txt, time: 'এইমাত্র'),
                            );
                          });
                          setState(() {});
                          replyCtrl.clear();
                        },
                        icon: const Icon(Icons.send_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
