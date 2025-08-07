import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:timecode/providers/totp_account_provider.dart';
import 'package:timecode/providers/totp_count_down_provider.dart';
import 'package:timecode/providers/totp_provider.dart';
import 'package:timecode/views/scan_qr_code.dart';

class HomeView extends HookConsumerWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountsAsync = ref.watch(totpAccountsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Your Accounts')),
      body: accountsAsync.when(
        data: (accounts) {
          if (accounts.isEmpty) {
            return const Center(child: Text('No accounts found.'));
          }
          return ListView.builder(
            itemCount: accounts.length,
            itemBuilder: (context, index) {
              final acc = accounts[index];
              return InkWell(
                onTap:
                    () => showDialog(
                      context: context,
                      builder: (context) {
                        return Consumer(
                          builder: (context, ref, _) {
                            final otpCode = ref.watch(tOTPProvider(acc.secret));
                            final secondsLeft = ref.watch(
                              totpCountdownProvider,
                            );

                            return AlertDialog(
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    otpCode,
                                    style: const TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    '🔄 Refreshing in ${secondsLeft}s',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  child: const Text('Close'),
                                ),
                              ],
                            );
                          },
                        );
                      },
                    ),

                child: ListTile(title: Text(acc.label), subtitle: Text(acc.id)),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (context) => const ScanQrCode()));
        },

        child: const Icon(Icons.add),
      ),
    );
  }
}
