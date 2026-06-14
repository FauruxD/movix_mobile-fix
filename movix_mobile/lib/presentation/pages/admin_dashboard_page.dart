import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/services/web_file_picker.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/api_error.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/admin_stats_model.dart';
import '../../data/models/admin_user_model.dart';
import '../../data/models/movie_form_model.dart';
import '../../data/models/movie_model.dart';
import '../providers/app_providers.dart';
import '../widgets/empty_state.dart';

class AdminDashboardPage extends ConsumerStatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  ConsumerState<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends ConsumerState<AdminDashboardPage> {
  var _tab = _AdminTab.movies;

  @override
  Widget build(BuildContext context) {
    final stats = ref.watch(adminStatsProvider);
    final movies = ref.watch(adminMoviesProvider);
    final users = ref.watch(adminUsersProvider);
    final padding = Responsive.pagePadding(context);

    return Scaffold(
      backgroundColor: AppColors.black,
      body: SafeArea(
        child: Column(
          children: [
            _AdminHeader(
              onHome: () => context.go('/home'),
              onLogout: () async {
                await ref.read(authControllerProvider.notifier).logout();
                if (context.mounted) context.go('/home');
              },
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.yellow,
                backgroundColor: AppColors.card,
                onRefresh: () async {
                  ref
                    ..invalidate(adminStatsProvider)
                    ..invalidate(adminMoviesProvider)
                    ..invalidate(adminUsersProvider);
                },
                child: ListView(
                  padding: EdgeInsets.fromLTRB(padding, 24, padding, 34),
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 860),
                        child: Column(
                          children: [
                            stats.when(
                              loading: () => const _StatsLoading(),
                              error: (error, stackTrace) => EmptyState(
                                title: 'Gagal memuat dashboard',
                                message: apiErrorMessage(error),
                              ),
                              data: (item) => _StatsRow(stats: item),
                            ),
                            const SizedBox(height: 18),
                            _AdminTabs(
                              active: _tab,
                              onChanged: (tab) => setState(() => _tab = tab),
                            ),
                            const SizedBox(height: 22),
                            if (_tab == _AdminTab.movies)
                              movies.when(
                                loading: () => const Center(
                                  child: CircularProgressIndicator(
                                    color: AppColors.yellow,
                                  ),
                                ),
                                error: (error, stackTrace) => EmptyState(
                                  title: 'Gagal memuat film',
                                  message: apiErrorMessage(error),
                                ),
                                data: (items) => _MovieAdminSection(
                                  movies: items,
                                  onAdd: () => _openMovieForm(),
                                  onEdit: _openMovieForm,
                                  onDelete: _confirmDeleteMovie,
                                ),
                              )
                            else
                              users.when(
                                loading: () => const Center(
                                  child: CircularProgressIndicator(
                                    color: AppColors.yellow,
                                  ),
                                ),
                                error: (error, stackTrace) => EmptyState(
                                  title: 'Gagal memuat user',
                                  message: apiErrorMessage(error),
                                ),
                                data: (items) => _UserAdminSection(
                                  users: items,
                                  onAdd: () => _openUserForm(),
                                  onEdit: _openUserForm,
                                  onDelete: _confirmDeleteUser,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openMovieForm([Movie? movie]) async {
    await showDialog<void>(
      context: context,
      builder: (_) => MovieFormDialog(movie: movie),
    );
  }

  Future<void> _openUserForm([AdminUser? user]) async {
    await showDialog<void>(
      context: context,
      builder: (_) => UserFormDialog(user: user),
    );
  }

  Future<void> _confirmDeleteMovie(Movie movie) async {
    final confirmed = await _confirm(
      title: 'Hapus Film',
      message: 'Hapus "${movie.title}" dari database?',
    );
    if (!confirmed) return;

    await ref.read(adminActionsProvider.notifier).deleteMovie(movie.id);
    _showActionResult('Film berhasil dihapus');
  }

  Future<void> _confirmDeleteUser(AdminUser user) async {
    final confirmed = await _confirm(
      title: 'Hapus User',
      message: 'Hapus akun ${user.email}?',
    );
    if (!confirmed) return;

    await ref.read(adminActionsProvider.notifier).deleteUser(user.id);
    _showActionResult('User berhasil dihapus');
  }

  Future<bool> _confirm({
    required String title,
    required String message,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _showActionResult(String successMessage) {
    final action = ref.read(adminActionsProvider);
    final messenger = ScaffoldMessenger.of(context);
    if (action.hasError) {
      messenger.showSnackBar(
        SnackBar(content: Text(apiErrorMessage(action.error!))),
      );
      return;
    }
    messenger.showSnackBar(SnackBar(content: Text(successMessage)));
  }
}

enum _AdminTab { movies, users }

class _AdminHeader extends StatelessWidget {
  const _AdminHeader({required this.onHome, required this.onLogout});

  final VoidCallback onHome;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: const BoxDecoration(
        color: AppColors.black,
        border: Border(bottom: BorderSide(color: Color(0x33FFFFFF))),
      ),
      child: Row(
        children: [
          const Icon(Icons.admin_panel_settings, color: AppColors.yellow),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Admin Dashboard',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.yellow,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Beranda',
            onPressed: onHome,
            icon: const Icon(Icons.home_outlined),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: onLogout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
    );
  }
}

class _StatsLoading extends StatelessWidget {
  const _StatsLoading();

  @override
  Widget build(BuildContext context) {
    return _StatsRow(
      stats: const AdminStats(totalFilms: 0, totalUsers: 0),
      loading: true,
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.stats, this.loading = false});

  final AdminStats stats;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);
    final filmCard = _StatCard(
      title: 'Total Film',
      value: loading ? '-' : '${stats.totalFilms}',
      icon: Icons.movie,
    );
    final userCard = _StatCard(
      title: 'Total User',
      value: loading ? '-' : '${stats.totalUsers}',
      icon: Icons.groups,
    );

    if (isTablet) {
      return Row(
        children: [
          Expanded(child: filmCard),
          const SizedBox(width: 14),
          Expanded(child: userCard),
        ],
      );
    }

    return Column(children: [filmCard, const SizedBox(height: 14), userCard]);
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 96,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0x55FFFFFF)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFFD4D4D4),
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          Icon(icon, color: AppColors.yellow, size: 24),
        ],
      ),
    );
  }
}

class _AdminTabs extends StatelessWidget {
  const _AdminTabs({required this.active, required this.onChanged});

  final _AdminTab active;
  final ValueChanged<_AdminTab> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2B2B2B),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        children: [
          Expanded(
            child: _AdminTabButton(
              label: 'Kelola Film',
              active: active == _AdminTab.movies,
              onTap: () => onChanged(_AdminTab.movies),
            ),
          ),
          Expanded(
            child: _AdminTabButton(
              label: 'Kelola User',
              active: active == _AdminTab.users,
              onTap: () => onChanged(_AdminTab.users),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminTabButton extends StatelessWidget {
  const _AdminTabButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? Colors.black : Colors.transparent,
      borderRadius: BorderRadius.circular(7),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(7),
        child: SizedBox(
          height: 44,
          child: Center(
            child: Text(
              label,
              style: const TextStyle(fontSize: 14, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}

class _MovieAdminSection extends StatelessWidget {
  const _MovieAdminSection({
    required this.movies,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  final List<Movie> movies;
  final VoidCallback onAdd;
  final ValueChanged<Movie> onEdit;
  final ValueChanged<Movie> onDelete;

  @override
  Widget build(BuildContext context) {
    return _AdminSectionShell(
      title: 'Daftar Film',
      subtitle: 'Kelola data films dari MySQL',
      action: IconButton.filled(
        tooltip: 'Tambah film',
        onPressed: onAdd,
        icon: const Icon(Icons.add, size: 18),
        style: IconButton.styleFrom(
          backgroundColor: AppColors.yellow,
          foregroundColor: Colors.black,
        ),
      ),
      child: movies.isEmpty
          ? const EmptyState(
              title: 'Belum ada film',
              message: 'Tambahkan film pertama dari tombol tambah.',
            )
          : ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: movies.length,
              separatorBuilder: (_, _) =>
                  const Divider(color: Color(0x22FFFFFF)),
              itemBuilder: (context, index) {
                final movie = movies[index];
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    movie.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(
                    '${movie.year} - ${movie.genre} - ${movie.rating.toStringAsFixed(1)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: _RowActions(
                    onEdit: () => onEdit(movie),
                    onDelete: () => onDelete(movie),
                  ),
                );
              },
            ),
    );
  }
}

class _UserAdminSection extends StatelessWidget {
  const _UserAdminSection({
    required this.users,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  final List<AdminUser> users;
  final VoidCallback onAdd;
  final ValueChanged<AdminUser> onEdit;
  final ValueChanged<AdminUser> onDelete;

  @override
  Widget build(BuildContext context) {
    final format = DateFormat('yyyy-MM-dd');
    return _AdminSectionShell(
      title: 'Daftar User',
      subtitle: 'Kelola pengguna dari database',
      action: IconButton.filled(
        tooltip: 'Tambah user',
        onPressed: onAdd,
        icon: const Icon(Icons.person_add_alt_1, size: 18),
        style: IconButton.styleFrom(
          backgroundColor: AppColors.yellow,
          foregroundColor: Colors.black,
        ),
      ),
      child: users.isEmpty
          ? const EmptyState(
              title: 'Belum ada user',
              message: 'Tambahkan user dari tombol tambah.',
            )
          : ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: users.length,
              separatorBuilder: (_, _) =>
                  const Divider(color: Color(0x22FFFFFF)),
              itemBuilder: (context, index) {
                final user = users[index];
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    user.email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(
                    '${user.role} - ${format.format(user.createdAt)}',
                  ),
                  trailing: _RowActions(
                    onEdit: () => onEdit(user),
                    onDelete: () => onDelete(user),
                  ),
                );
              },
            ),
    );
  }
}

class _AdminSectionShell extends StatelessWidget {
  const _AdminSectionShell({
    required this.title,
    required this.subtitle,
    required this.child,
    required this.action,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border.all(color: const Color(0x66FFFFFF)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              action,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _RowActions extends StatelessWidget {
  const _RowActions({required this.onEdit, required this.onDelete});

  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Edit',
          onPressed: onEdit,
          icon: const Icon(Icons.edit_outlined, size: 18),
        ),
        IconButton(
          tooltip: 'Hapus',
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline, size: 18),
        ),
      ],
    );
  }
}

class MovieFormDialog extends ConsumerStatefulWidget {
  const MovieFormDialog({super.key, this.movie});

  final Movie? movie;

  @override
  ConsumerState<MovieFormDialog> createState() => _MovieFormDialogState();
}

class _MovieFormDialogState extends ConsumerState<MovieFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _genre;
  late final TextEditingController _year;
  late final TextEditingController _rating;
  late final TextEditingController _posterPath;
  late final TextEditingController _videoPath;
  String? _posterFileName;
  Uint8List? _posterFileBytes;

  @override
  void initState() {
    super.initState();
    final movie = widget.movie;
    _title = TextEditingController(text: movie?.title ?? '');
    _description = TextEditingController(text: movie?.description ?? '');
    _genre = TextEditingController(text: movie?.genre ?? '');
    _year = TextEditingController(text: movie == null ? '' : '${movie.year}');
    _rating = TextEditingController(
      text: movie == null ? '' : movie.rating.toStringAsFixed(1),
    );
    _posterPath = TextEditingController(
      text: movie?.posterPath ?? 'placeholder.jpg',
    );
    _videoPath = TextEditingController(text: movie?.videoPath ?? '');
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _genre.dispose();
    _year.dispose();
    _rating.dispose();
    _posterPath.dispose();
    _videoPath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final action = ref.watch(adminActionsProvider);
    final loading = action.isLoading;
    final isEdit = widget.movie != null;

    return Dialog(
      backgroundColor: Colors.black,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Colors.white24),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _DialogTitle(
                  title: isEdit ? 'Edit Film' : 'Tambah Film Baru',
                  onClose: () => Navigator.of(context).pop(),
                ),
                const SizedBox(height: 12),
                _AdminInput(
                  controller: _title,
                  label: 'Judul Film',
                  hint: 'Masukkan judul film',
                ),
                _AdminInput(
                  controller: _description,
                  label: 'Deskripsi Film',
                  hint: 'Masukkan sinopsis',
                  maxLines: 4,
                ),
                _AdminInput(
                  controller: _genre,
                  label: 'Genre',
                  hint: 'Action, Drama, dll',
                ),
                Row(
                  children: [
                    Expanded(
                      child: _AdminInput(
                        controller: _year,
                        label: 'Tahun Rilis',
                        hint: '2025',
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _AdminInput(
                        controller: _rating,
                        label: 'Rating',
                        hint: '8.5',
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                _AdminInput(
                  controller: _posterPath,
                  label: 'Poster Path',
                  hint: 'placeholder.jpg atau URL',
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: loading ? null : _pickPoster,
                    icon: const Icon(Icons.image_outlined, size: 18),
                    label: Text(
                      _posterFileName == null
                          ? 'Pilih Poster'
                          : 'Poster dipilih',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _AdminInput(
                  controller: _videoPath,
                  label: 'Video / Archive Identifier',
                  hint: 'night_of_the_living_dead atau URL MP4',
                ),
                if (action.hasError)
                  _DialogError(message: apiErrorMessage(action.error!)),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: loading ? null : _submit,
                    child: loading
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.black,
                            ),
                          )
                        : Text(isEdit ? 'SIMPAN PERUBAHAN' : 'SIMPAN'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickPoster() async {
    final image = await pickPosterFile();
    if (image == null) return;
    setState(() {
      _posterFileName = image.name;
      _posterFileBytes = image.bytes;
      _posterPath.text = image.name;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final form = MovieFormData(
      title: _title.text.trim(),
      description: _description.text.trim(),
      genre: _genre.text.trim(),
      year: int.tryParse(_year.text.trim()) ?? 0,
      videoPath: _videoPath.text.trim(),
      posterPath: _posterPath.text.trim().isEmpty
          ? 'placeholder.jpg'
          : _posterPath.text.trim(),
      rating: double.tryParse(_rating.text.trim().replaceAll(',', '.')) ?? 0,
      posterFileName: _posterFileName,
      posterFileBytes: _posterFileBytes,
    );

    final notifier = ref.read(adminActionsProvider.notifier);
    if (widget.movie == null) {
      await notifier.createMovie(form);
    } else {
      await notifier.updateMovie(widget.movie!.id, form);
    }

    final action = ref.read(adminActionsProvider);
    if (!mounted || action.hasError) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.movie == null
              ? 'Film berhasil ditambahkan'
              : 'Film berhasil diperbarui',
        ),
      ),
    );
  }
}

class UserFormDialog extends ConsumerStatefulWidget {
  const UserFormDialog({super.key, this.user});

  final AdminUser? user;

  @override
  ConsumerState<UserFormDialog> createState() => _UserFormDialogState();
}

class _UserFormDialogState extends ConsumerState<UserFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _email;
  late final TextEditingController _password;
  late String _role;

  @override
  void initState() {
    super.initState();
    _email = TextEditingController(text: widget.user?.email ?? '');
    _password = TextEditingController();
    _role = widget.user?.role ?? 'User';
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final action = ref.watch(adminActionsProvider);
    final loading = action.isLoading;
    final isEdit = widget.user != null;

    return Dialog(
      backgroundColor: Colors.black,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Colors.white24),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _DialogTitle(
                  title: isEdit ? 'Edit User' : 'Tambah User',
                  onClose: () => Navigator.of(context).pop(),
                ),
                const SizedBox(height: 12),
                _AdminInput(
                  controller: _email,
                  label: 'Email',
                  hint: 'admin@gmail.com',
                  keyboardType: TextInputType.emailAddress,
                ),
                DropdownButtonFormField<String>(
                  initialValue: _role,
                  dropdownColor: AppColors.card,
                  decoration: const InputDecoration(labelText: 'Role'),
                  items: const [
                    DropdownMenuItem(value: 'User', child: Text('User')),
                    DropdownMenuItem(value: 'Admin', child: Text('Admin')),
                  ],
                  onChanged: loading
                      ? null
                      : (value) => setState(() => _role = value ?? 'User'),
                ),
                const SizedBox(height: 14),
                _AdminInput(
                  controller: _password,
                  label: isEdit ? 'Password Baru' : 'Password',
                  hint: isEdit
                      ? 'Kosongkan jika tidak diganti'
                      : 'Minimal 6 karakter',
                  obscureText: true,
                  required: !isEdit,
                ),
                if (action.hasError)
                  _DialogError(message: apiErrorMessage(action.error!)),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: loading ? null : _submit,
                    child: loading
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.black,
                            ),
                          )
                        : Text(isEdit ? 'SIMPAN PERUBAHAN' : 'SIMPAN'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final form = UserFormData(
      email: _email.text.trim(),
      role: _role,
      password: _password.text,
    );

    final notifier = ref.read(adminActionsProvider.notifier);
    if (widget.user == null) {
      await notifier.createUser(form);
    } else {
      await notifier.updateUser(widget.user!.id, form);
    }

    final action = ref.read(adminActionsProvider);
    if (!mounted || action.hasError) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.user == null
              ? 'User berhasil ditambahkan'
              : 'User berhasil diperbarui',
        ),
      ),
    );
  }
}

class _DialogTitle extends StatelessWidget {
  const _DialogTitle({required this.title, required this.onClose});

  final String title;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
          ),
        ),
        IconButton(onPressed: onClose, icon: const Icon(Icons.close)),
      ],
    );
  }
}

class _AdminInput extends StatelessWidget {
  const _AdminInput({
    required this.controller,
    required this.label,
    required this.hint,
    this.keyboardType,
    this.maxLines = 1,
    this.obscureText = false,
    this.required = true,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final TextInputType? keyboardType;
  final int maxLines;
  final bool obscureText;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        obscureText: obscureText,
        validator: (value) {
          if (!required) return null;
          if ((value ?? '').trim().isEmpty) return '$label wajib diisi';
          return null;
        },
        decoration: InputDecoration(labelText: label, hintText: hint),
      ),
    );
  }
}

class _DialogError extends StatelessWidget {
  const _DialogError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 4, bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.red.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.red.withValues(alpha: 0.45)),
      ),
      child: Text(message, style: const TextStyle(fontSize: 12)),
    );
  }
}
