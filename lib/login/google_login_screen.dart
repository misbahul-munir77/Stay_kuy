import 'package:flutter/material.dart';
import '../main.dart';

class GoogleLoginScreen extends StatelessWidget {
  const GoogleLoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final accounts = [
      _GoogleAccount(
        name: 'Fatih Mumtaza Nasution',
        email: 'fatihmumtazah@gmail.com',
        color: const Color(0xFFFFC107),
        initial: 'F',
      ),
      _GoogleAccount(
        name: 'Fahriz Pratama',
        email: 'fahrizpratama@gmail.com',
        color: const Color(0xFF673AB7),
        initial: 'F',
      ),
      _GoogleAccount(
        name: 'Tegar Santoso',
        email: 'tegarsantoso@gmail.com',
        color: const Color(0xFF009688),
        initial: 'T',
      ),
      _GoogleAccount(
        name: 'Misbahul Munir',
        email: 'misbahulmunir@gmail.com',
        color: const Color(0xFFF44336),
        initial: 'M',
      ),
      _GoogleAccount(
        name: 'Muhammad Hugo Pratama',
        email: 'mhdhugopratama@gmail.com',
        color: const Color(0xFFE91E63),
        initial: 'M',
      ),
      _GoogleAccount(
        name: 'Padil Agustianda Matondang',
        email: 'padilagustianda@gmail.com',
        color: const Color(0xFF3F51B5),
        initial: 'P',
      ),
    ];

    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 360),
            margin: const EdgeInsets.symmetric(vertical: 16),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: 86,
                  height: 86,
                  decoration: const BoxDecoration(
                    color: MyApp.primaryBlue,
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Text(
                      'StayKuy',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Pilih akun',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'untuk melanjutkan ke Google',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 24),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: accounts.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final account = accounts[index];
                    return _GoogleAccountTile(account: account);
                  },
                ),
                const SizedBox(height: 16),
                _AddAccountTile(onTap: () {
                  // TODO: Implementasi login Google sesungguhnya
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Menambahkan akun baru...'),
                    ),
                  );
                }),
                const SizedBox(height: 24),
                Text.rich(
                  TextSpan(
                    text:
                        'Untuk melanjutkan, Google akan membagikan nama, alamat email, dan foto profil Anda ke StayKuy. Sebelum menggunakan aplikasi ini, tinjau ',
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      height: 1.4,
                    ),
                    children: const [
                      TextSpan(
                        text: 'kebijakan privasi',
                        style: TextStyle(
                          color: Colors.blue,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                      TextSpan(text: ' dan '),
                      TextSpan(
                        text: 'persyaratan layanan',
                        style: TextStyle(
                          color: Colors.blue,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                      TextSpan(text: '-nya.'),
                    ],
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GoogleAccount {
  final String name;
  final String email;
  final Color color;
  final String initial;

  const _GoogleAccount({
    required this.name,
    required this.email,
    required this.color,
    required this.initial,
  });
}

class _GoogleAccountTile extends StatelessWidget {
  final _GoogleAccount account;

  const _GoogleAccountTile({required this.account});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Masuk sebagai ${account.email}'),
            backgroundColor: Colors.green,
          ),
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: account.color,
              child: Text(
                account.initial,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    account.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    account.email,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 14),
          ],
        ),
      ),
    );
  }
}

class _AddAccountTile extends StatelessWidget {
  final VoidCallback onTap;

  const _AddAccountTile({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.grey.shade200,
              child: const Icon(Icons.person_add, color: Colors.black54),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Tambahkan akun lain',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 14),
          ],
        ),
      ),
    );
  }
}


