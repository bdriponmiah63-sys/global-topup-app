import 'package:flutter/material.dart';

class OperatorInfo {
  final String name;
  final Color color;

  const OperatorInfo(this.name, this.color);
}

class PackageItem {
  final String operatorName;
  final String title;
  final String validity;
  final double amount;

  const PackageItem({
    required this.operatorName,
    required this.title,
    required this.validity,
    required this.amount,
  });
}

class CountryInfo {
  final String code;
  final String name;
  final String flag;
  final String dialCode;
  final String currency;
  final String symbol;
  final double ratePerUsd;
  final String phoneHint;
  final List<double> quickAmounts;
  final List<OperatorInfo> operators;
  final List<PackageItem> packages;

  const CountryInfo({
    required this.code,
    required this.name,
    required this.flag,
    required this.dialCode,
    required this.currency,
    required this.symbol,
    required this.ratePerUsd,
    required this.phoneHint,
    required this.quickAmounts,
    required this.operators,
    required this.packages,
  });
}

class TransactionRecord {
  final String id;
  final String countryFlag;
  final String operatorName;
  final String phone;
  final String localAmountText;
  final double usdCost;
  final String timeLabel;
  final bool isSuccess;

  const TransactionRecord({
    required this.id,
    required this.countryFlag,
    required this.operatorName,
    required this.phone,
    required this.localAmountText,
    required this.usdCost,
    required this.timeLabel,
    this.isSuccess = true,
  });
}

const List<CountryInfo> kCountries = [
  CountryInfo(
    code: 'BD',
    name: 'বাংলাদেশ',
    flag: '🇧🇩',
    dialCode: '+880',
    currency: 'BDT',
    symbol: '৳',
    ratePerUsd: 120.0,
    phoneHint: '17XXXXXXXX',
    quickAmounts: [50, 100, 200, 500, 1000],
    operators: [
      OperatorInfo('Grameenphone', Color(0xFF0078D4)),
      OperatorInfo('Banglalink', Color(0xFFF97316)),
      OperatorInfo('Robi', Color(0xFFDC2626)),
      OperatorInfo('Airtel', Color(0xFFE11D48)),
      OperatorInfo('Teletalk', Color(0xFF16A34A)),
    ],
    packages: [
      PackageItem(operatorName: 'Grameenphone', title: '10 GB ইন্টারনেট', validity: '৩০ দিন', amount: 299),
      PackageItem(operatorName: 'Robi', title: '15 GB + 200 মিনিট', validity: '৩০ দিন', amount: 399),
      PackageItem(operatorName: 'Banglalink', title: '25 GB ইন্টারনেট', validity: '৩০ দিন', amount: 499),
      PackageItem(operatorName: 'Airtel', title: '5 GB ইন্টারনেট', validity: '৭ দিন', amount: 119),
    ],
  ),
  CountryInfo(
    code: 'MY',
    name: 'মালয়েশিয়া',
    flag: '🇲🇾',
    dialCode: '+60',
    currency: 'MYR',
    symbol: 'RM',
    ratePerUsd: 4.5,
    phoneHint: '123456789',
    quickAmounts: [10, 20, 30, 50, 100],
    operators: [
      OperatorInfo('Maxis', Color(0xFF16A34A)),
      OperatorInfo('CelcomDigi', Color(0xFF2563EB)),
      OperatorInfo('U Mobile', Color(0xFFF97316)),
      OperatorInfo('Tune Talk', Color(0xFFDC2626)),
      OperatorInfo('Unifi', Color(0xFF7C3AED)),
    ],
    packages: [
      PackageItem(operatorName: 'Maxis', title: 'Hotlink 35 GB Unlimited', validity: '৩০ দিন', amount: 35),
      PackageItem(operatorName: 'CelcomDigi', title: '40 GB + Unlimited Call', validity: '৩০ দিন', amount: 39),
      PackageItem(operatorName: 'U Mobile', title: 'GX38 Unlimited Data', validity: '৩০ দিন', amount: 38),
      PackageItem(operatorName: 'Tune Talk', title: '20 GB Social Bundle', validity: '৩০ দিন', amount: 25),
    ],
  ),
  CountryInfo(
    code: 'SG',
    name: 'সিঙ্গাপুর',
    flag: '🇸🇬',
    dialCode: '+65',
    currency: 'SGD',
    symbol: 'S\$',
    ratePerUsd: 1.35,
    phoneHint: '81234567',
    quickAmounts: [5, 10, 15, 20, 50],
    operators: [
      OperatorInfo('Singtel', Color(0xFFDC2626)),
      OperatorInfo('StarHub', Color(0xFF16A34A)),
      OperatorInfo('M1', Color(0xFFF59E0B)),
      OperatorInfo('SIMBA', Color(0xFF0EA5E9)),
    ],
    packages: [
      PackageItem(operatorName: 'Singtel', title: '100 GB Data Plan', validity: '২৮ দিন', amount: 15),
      PackageItem(operatorName: 'StarHub', title: '80 GB + 500 IDD Min', validity: '৩০ দিন', amount: 18),
      PackageItem(operatorName: 'M1', title: '60 GB Monthly Pack', validity: '৩০ দিন', amount: 14),
      PackageItem(operatorName: 'SIMBA', title: '100 GB + Roaming', validity: '৩০ দিন', amount: 10),
    ],
  ),
  CountryInfo(
    code: 'ID',
    name: 'ইন্দোনেশিয়া',
    flag: '🇮🇩',
    dialCode: '+62',
    currency: 'IDR',
    symbol: 'Rp',
    ratePerUsd: 16000.0,
    phoneHint: '81234567890',
    quickAmounts: [25000, 50000, 100000, 150000],
    operators: [
      OperatorInfo('Telkomsel', Color(0xFFDC2626)),
      OperatorInfo('Indosat', Color(0xFFF59E0B)),
      OperatorInfo('XL Axiata', Color(0xFF2563EB)),
      OperatorInfo('Smartfren', Color(0xFFE11D48)),
      OperatorInfo('Tri', Color(0xFF7C3AED)),
    ],
    packages: [
      PackageItem(operatorName: 'Telkomsel', title: '15 GB Combo Sakti', validity: '৩০ দিন', amount: 50000),
      PackageItem(operatorName: 'Indosat', title: '25 GB Freedom Internet', validity: '৩০ দিন', amount: 65000),
      PackageItem(operatorName: 'XL Axiata', title: '30 GB Xtra Combo', validity: '৩০ দিন', amount: 75000),
      PackageItem(operatorName: 'Tri', title: '12 GB Happy Data', validity: '৩০ দিন', amount: 35000),
    ],
  ),
  CountryInfo(
    code: 'NP',
    name: 'নেপাল',
    flag: '🇳🇵',
    dialCode: '+977',
    currency: 'NPR',
    symbol: 'रू',
    ratePerUsd: 135.0,
    phoneHint: '98XXXXXXXX',
    quickAmounts: [50, 100, 200, 500, 1000],
    operators: [
      OperatorInfo('Ncell', Color(0xFF7C3AED)),
      OperatorInfo('Nepal Telecom', Color(0xFF2563EB)),
      OperatorInfo('SmartCell', Color(0xFF16A34A)),
    ],
    packages: [
      PackageItem(operatorName: 'Ncell', title: '10 GB All Time Data', validity: '৩০ দিন', amount: 250),
      PackageItem(operatorName: 'Nepal Telecom', title: '12 GB Monthly Pack', validity: '২৮ দিন', amount: 299),
      PackageItem(operatorName: 'Ncell', title: '5 GB + 100 Min', validity: '৭ দিন', amount: 150),
      PackageItem(operatorName: 'SmartCell', title: '20 GB Super Data', validity: '৩০ দিন', amount: 399),
    ],
  ),
];

class TicketMessage {
  final String sender;
  final String text;
  final String time;

  const TicketMessage({
    required this.sender,
    required this.text,
    required this.time,
  });
}

class SupportTicket {
  final String id;
  final String subject;
  String status; // 'open', 'in_progress', 'resolved'
  final String priority; // 'high', 'medium', 'low'
  final String phoneOrRef;
  final String assignedAgent;
  final String createdAt;
  final List<TicketMessage> messages;

  SupportTicket({
    required this.id,
    required this.subject,
    required this.status,
    this.priority = 'medium',
    this.phoneOrRef = '',
    this.assignedAgent = 'অপেক্ষমাণ',
    required this.createdAt,
    required this.messages,
  });
}

class DepositRequest {
  final String id;
  final String method;
  final String senderAccount;
  final String trxId;
  final double amountUsd;
  final String timeLabel;
  String status; // 'pending', 'verified', 'rejected'

  DepositRequest({
    required this.id,
    required this.method,
    required this.senderAccount,
    required this.trxId,
    required this.amountUsd,
    required this.timeLabel,
    this.status = 'pending',
  });
}
