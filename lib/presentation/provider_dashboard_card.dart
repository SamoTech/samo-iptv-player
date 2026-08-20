import 'package:flutter/material.dart';

import '../application/provider_application.dart';
import '../domain/xtream_models.dart';

final class ProviderDashboardCard extends StatelessWidget {
  const ProviderDashboardCard({required this.state, super.key});

  final ProviderApplicationState state;

  @override
  Widget build(BuildContext context) {
    final providerId = state.activeProviderId;
    if (providerId == null) return const SizedBox.shrink();

    final server = state.serverInfo;
    final account = state.accountInfo;
    final expiration = account?.expiration ?? ExpirationInfo.notAvailable;
    final capabilities = state.providerCapabilities;
    final status = account == null
        ? 'NOT_AVAILABLE'
        : _accountStatus(account.accountStatus);
    final expirationStatus = _subscriptionStatus(expiration.status);
    final connections =
        account?.activeConnections != null || account?.maxConnections != null
        ? '${_value(account?.activeConnections)} / ${_value(account?.maxConnections)}'
        : 'NOT_AVAILABLE';

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: ExpansionTile(
        initiallyExpanded: true,
        leading: Icon(
          state.health?.isHealthy == true
              ? Icons.cloud_done_outlined
              : Icons.cloud_outlined,
        ),
        title: Text(server?.name ?? 'Provider $providerId'),
        subtitle: Text(
          '${server?.status ?? 'Connection status unavailable'} · '
          '${server?.protocol ?? 'Protocol unavailable'}',
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          _DashboardGrid(
            items: [
              ('Server', _value(server?.serverUrl ?? server?.hostname)),
              ('Server time zone', _value(server?.timezone)),
              ('Server version', _value(server?.version)),
              ('Account', _value(account?.status)),
              ('Account state', status),
              ('Expiration', _formatExpiration(expiration)),
              ('Subscription', expirationStatus),
              ('Remaining', _remaining(expiration)),
              ('Connections', connections),
              (
                'Trial',
                account == null
                    ? 'NOT_AVAILABLE'
                    : account.isTrial
                    ? 'Yes'
                    : 'No',
              ),
              ('Live TV', _flag(capabilities?.liveTv)),
              ('VOD', _flag(capabilities?.vod)),
              ('Series', _flag(capabilities?.series)),
              ('EPG', _flag(capabilities?.epg)),
              ('Catch-up', _flag(capabilities?.catchup)),
              ('Search', _flag(capabilities?.search)),
            ],
          ),
        ],
      ),
    );
  }

  String _value(Object? value) => value?.toString() ?? 'NOT_AVAILABLE';

  String _flag(bool? value) => value == null
      ? 'NOT_AVAILABLE'
      : value
      ? 'Available'
      : 'Not supported';

  String _remaining(ExpirationInfo expiration) {
    if (!expiration.isAvailable) return 'NOT_AVAILABLE';
    final days = expiration.daysRemaining;
    final hours = expiration.hoursRemaining;
    if (days == null || hours == null) return 'NOT_AVAILABLE';
    return '$days days / $hours hours';
  }

  String _formatExpiration(ExpirationInfo expiration) {
    if (!expiration.isAvailable || expiration.expiresAt == null) {
      return 'NOT_AVAILABLE';
    }
    final zone = expiration.timezone ?? 'UTC';
    return '${expiration.expiresAt!.toUtc().toIso8601String()} ($zone)';
  }

  String _accountStatus(AccountStatus status) => switch (status) {
    AccountStatus.active => 'ACTIVE',
    AccountStatus.disabled => 'DISABLED',
    AccountStatus.expired => 'EXPIRED',
    AccountStatus.unknown => 'UNKNOWN',
  };

  String _subscriptionStatus(SubscriptionStatus status) => switch (status) {
    SubscriptionStatus.active => 'ACTIVE',
    SubscriptionStatus.expiringSoon => 'EXPIRING SOON',
    SubscriptionStatus.expired => 'EXPIRED',
    SubscriptionStatus.unknown => 'UNKNOWN / NOT_AVAILABLE',
  };
}

final class _DashboardGrid extends StatelessWidget {
  const _DashboardGrid({required this.items});

  final List<(String, String)> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 760 ? 3 : 2;
        final width = (constraints.maxWidth - ((columns - 1) * 12)) / columns;
        return Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            for (final (label, value) in items)
              SizedBox(
                width: width,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(value, maxLines: 2, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
