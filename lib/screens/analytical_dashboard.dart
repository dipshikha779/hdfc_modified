import 'package:flutter/material.dart';
import '../widgets/donut_chart.dart';
import '../widgets/info_card.dart';
import '../widgets/custom_appbar.dart';
import '../models/policy_model.dart';
import 'dashboard_screen.dart';

class AnalyticsDashboard extends StatelessWidget {
  final String customerName;
  final String customerId;

  const AnalyticsDashboard({
    super.key,
    required this.customerName,
    required this.customerId,
  });

  String getCoverageLabel(double percent) {
    if (percent < 25) {
      return "Verify";
    } else if (percent < 50) {
      return "Fair";
    } else if (percent < 75) {
      return "Covered";
    } else {
      return "Protected";
    }
  }

  String getRiskStatus(double percent) {
    if (percent < 40) {
      return "HIGH";
    } else if (percent <= 70) {
      return "MODERATE";
    } else {
      return "LOW";
    }
  }

  @override
  Widget build(BuildContext context) {

    final policies = PolicyData.getSamplePolicies();

    final totalPolicies = policies.length;

    final totalProtection = policies
        .where((p) => p.status != PolicyStatus.expired)
        .fold(0.0, (sum, p) => sum + p.sumInsured);

    final expiringSoon = 0;

    const double annualIncome = 2500000;

    final recommendedLifeCover = 15 * annualIncome;

    final existingLifeCover = policies
        .where((p) =>
            p.category == PolicyCategory.life &&
            p.status != PolicyStatus.expired)
        .fold(0.0, (sum, p) => sum + p.sumInsured);

    final protectionGap =
        (recommendedLifeCover - existingLifeCover).clamp(0.0, double.infinity);

    final recommendedLifeCoverAmount = 15 * annualIncome;

    final recommendedHealthCover = 0.5 * annualIncome;

    final recommendedVehicleCover = policies
        .where((p) =>
            (p.category == PolicyCategory.others ||
                p.name.toLowerCase().contains('motor')) &&
            p.status != PolicyStatus.expired)
        .fold(0.0, (sum, p) => sum + (p.idv ?? 0));

    final existingLifeCoverAmount = policies
        .where((p) =>
            p.category == PolicyCategory.life &&
            p.status != PolicyStatus.expired)
        .fold(0.0, (sum, p) => sum + p.sumInsured);

    final existingHealthCover = policies
        .where((p) =>
            p.category == PolicyCategory.health &&
            p.status != PolicyStatus.expired)
        .fold(0.0, (sum, p) => sum + p.sumInsured);

    final existingVehicleCover = policies
        .where((p) =>
            (p.category == PolicyCategory.others ||
                p.name.toLowerCase().contains('motor')) &&
            p.status != PolicyStatus.expired)
        .fold(0.0, (sum, p) => sum + p.sumInsured);

    final lifePercent = recommendedLifeCoverAmount > 0
        ? (existingLifeCoverAmount / recommendedLifeCoverAmount) * 100
        : 0.0;

    final healthPercent = recommendedHealthCover > 0
        ? (existingHealthCover / recommendedHealthCover) * 100
        : 0.0;

    final vehiclePercent = recommendedVehicleCover > 0
        ? (existingVehicleCover / recommendedVehicleCover) * 100
        : 0.0;

    final riskStatus = getRiskStatus(lifePercent);

    return Scaffold(
      backgroundColor: const Color(0xFFE9EDF3),

      appBar: CustomAppBar(
        customerName: customerName,
        customerId: customerId,
        onLogoTap: () {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (context) =>
                  DashboardScreen(customerId: customerId),
            ),
            (route) => false,
          );
        },
      ),

      body: LayoutBuilder(
        builder: (context, constraints) {

          final width = constraints.maxWidth;
          final isMobile = width < 600;

          double donutSpacing;

          if (width > 1300) {
            donutSpacing = 80;
          } else if (width > 900) {
            donutSpacing = 60;
          } else {
            donutSpacing = 30;
          }

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 16 : 40,
              vertical: isMobile ? 16 : 30,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                const Text(
                  "Coverage Insights",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 30),

                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    vertical: 30,
                    horizontal: isMobile ? 10 : 30,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.circular(isMobile ? 12 : 20),
                    boxShadow: isMobile
                        ? []
                        : const [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 15,
                              offset: Offset(0, 8),
                            )
                          ],
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: donutSpacing,
                    runSpacing: 40,
                    children: [

                      DonutChart(
                        title: "Life Insurance",
                        percent: lifePercent.toInt(),
                        label: getCoverageLabel(lifePercent),
                      ),

                      DonutChart(
                        title: "Health Insurance",
                        percent: healthPercent.toInt(),
                        label: getCoverageLabel(healthPercent),
                      ),

                      DonutChart(
                        title: "Vehicle Insurance",
                        percent: vehiclePercent.toInt(),
                        label: getCoverageLabel(vehiclePercent),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                LayoutBuilder(
                  builder: (context, constraints) {

                    final width = constraints.maxWidth;
                    double cardWidth;

                    if (width > 1300) {
                      cardWidth = (width / 4) - 24;
                    }
                    else if (width > 900) {
                      cardWidth = (width / 2) - 20;
                    }
                    else {
                      cardWidth = width;
                    }

                    return Wrap(
                      spacing: 24,
                      runSpacing: 24,
                      children: [

                        SizedBox(
                          width: cardWidth,
                          child: InfoCard(
                            icon: Icons.description_outlined,
                            color: const Color(0xFF2E49B8),
                            title: "Policies Linked",
                            value: "$totalPolicies",
                            subtitle: "check renewal schedule",
                          ),
                        ),

                        SizedBox(
                          width: cardWidth,
                          child: InfoCard(
                            icon: Icons.shield_outlined,
                            color: const Color(0xFF2E49B8),
                            title: "Total Protection",
                            value: "₹ ${_formatAmount(totalProtection)}",
                            subtitle: "sum of all insurance",
                          ),
                        ),

                        SizedBox(
                          width: cardWidth,
                          child: InfoCard(
                            icon: Icons.warning_amber_outlined,
                            color: const Color(0xFF2E49B8),
                            title: "Coverage Gap",
                            value: "₹ ${_formatAmount(protectionGap)}",
                            subtitle:
                                "recommended: ${_formatAmount(recommendedLifeCover)}",
                          ),
                        ),

                        SizedBox(
                          width: cardWidth,
                          child: InfoCard(
                            icon: Icons.bar_chart,
                            color: const Color(0xFF2E49B8),
                            title: "Risk Status",
                            value: riskStatus,
                            subtitle: "based on coverage %",
                          ),
                        ),
                      ],
                    );
                  },
                ),

              ],
            ),
          );
        },
      ),
    );
  }

  String _formatAmount(double amount) {
    if (amount >= 10000000) {
      return '${(amount / 10000000).toStringAsFixed(1)} Cr';
    } else if (amount >= 100000) {
      return '${(amount / 100000).toStringAsFixed(1)} L';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(0)}K';
    }
    return amount.toStringAsFixed(0);
  }
}
