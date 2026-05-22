import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/group_provider.dart';
import 'group_detail_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _groupNameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final token = await context.read<AuthProvider>().getValidToken();
      if (token == null) return;
context.read<GroupProvider>().fetchGroups(token);
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final groupProvider = context.watch<GroupProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Groups'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await auth.logout();
              if (mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }
            },
          ),
        ],
      ),
      body:
          groupProvider.error != null
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      groupProvider.error!,
                      style: const TextStyle(color: Colors.red),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () async {
                        final token =
                            await context.read<AuthProvider>().getValidToken();
                        if (token == null) return;
                        context.read<GroupProvider>().fetchGroups(token);
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              )
              : groupProvider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : groupProvider.groups.isEmpty
              ? const Center(child: Text('No groups yet. Create one!'))
              : ListView.builder(
                itemCount: groupProvider.groups.length,
                itemBuilder: (context, index) {
                  final group = groupProvider.groups[index];
                  return ListTile(
                    title: Text(group.name),
                    subtitle: Text('${group.members.length} members'),
                    onTap:
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => GroupDetailScreen(group: group),
                          ),
                        ),
                  );
                },
              ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final token = await context.read<AuthProvider>().getValidToken();
          if (token == null) return;
          _showCreateGroupDialog(context, token);
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showCreateGroupDialog(BuildContext context, String token) {
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text('Create Group'),
            content: TextField(
              controller: _groupNameController,
              decoration: const InputDecoration(labelText: 'Group Name'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  await context.read<GroupProvider>().createGroup(
                    token,
                    _groupNameController.text,
                  );
                  _groupNameController.clear();
                  if (mounted) Navigator.pop(context);
                },
                child: const Text('Create'),
              ),
            ],
          ),
    );
  }
}
