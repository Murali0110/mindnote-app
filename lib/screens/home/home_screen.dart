import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../models/note_model.dart';
import '../../services/overlay_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  String searchQuery = '';
  String selectedCategory = 'All';

  final List<NoteModel> notes = [
    NoteModel(
      title: 'First Note',
      desc: 'Idhu enoda first note...',
      color: const Color(0xFFFFF3CD),
      icon: Icons.lightbulb_rounded,
      date: 'Today',
      category: 'Ideas',
    ),
    NoteModel(
      title: 'Shopping List',
      desc: 'Paal, Bread, Muttai...',
      color: const Color(0xFFD1F2EB),
      icon: Icons.shopping_cart_rounded,
      date: 'Yesterday',
      category: 'Personal',
    ),
    NoteModel(
      title: 'Idea',
      desc: 'Pudhu app idea yosichiten...',
      color: const Color(0xFFD6EAF8),
      icon: Icons.psychology_rounded,
      date: '2 days ago',
      category: 'Ideas',
    ),
    NoteModel(
      title: 'Work Tasks',
      desc: 'Project tasks and pending work...',
      color: const Color(0xFFE9DDFD),
      icon: Icons.work_outline_rounded,
      date: '3 days ago',
      category: 'Work',
    ),
  ];

  final List<String> categories = ['All', 'Ideas', 'Personal', 'Work', 'Todo'];

  List<NoteModel> get filteredNotes {
    return notes.where((note) {
      final query = searchQuery.toLowerCase();
      final matchesSearch =
          note.title.toLowerCase().contains(query) ||
          note.desc.toLowerCase().contains(query);
      final matchesCategory =
          selectedCategory == 'All' || note.category == selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  void _goToPage(String route) {
    FocusScope.of(context).unfocus();
    _searchFocus.unfocus();
    Navigator.pushNamed(context, route);
  }

  void _onBottomNavTap(int index) {
    FocusScope.of(context).unfocus();
    _searchFocus.unfocus();
    const routes = [null, '/favorites', '/folders', '/calendar', '/profile'];
    if (routes[index] != null) {
      _goToPage(routes[index]!);
    }
  }

  // BUBBLE START
  Future<void> _startBubble() async {
    await OverlayService.showBubble();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Bubble ON! Ippo WhatsApp ku po - Bubble theriyum!'),
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visibleNotes = filteredNotes;
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        _searchFocus.unfocus();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => _goToPage('/profile'),
                          child: Container(
                            height: 50,
                            width: 50,
                            decoration: BoxDecoration(
                              color: AppColors.purple,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.person_rounded,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Hello, Macha 👋',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 13,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'Mindnote',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.darkText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // BUBBLE BUTTON - PUDHU 🔥
                        IconButton(
                          onPressed: _startBubble,
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.green.shade100,
                            foregroundColor: Colors.green,
                          ),
                          icon: const Icon(Icons.bubble_chart),
                          tooltip: 'Show Bubble',
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: () => _goToPage('/reminders'),
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.purple,
                          ),
                          icon: const Icon(Icons.notifications_outlined),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    const Text(
                      'Your thoughts,',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkText,
                        letterSpacing: -0.7,
                      ),
                    ),
                    Text(
                      'beautifully organized.',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.purple,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Ellaa ideas-um ore idathula save pannunga.',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: TextField(
                        controller: searchController,
                        focusNode: _searchFocus,
                        autofocus: false,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => _searchFocus.unfocus(),
                        onChanged: (value) =>
                            setState(() => searchQuery = value),
                        decoration: InputDecoration(
                          hintText: 'Search your notes...',
                          hintStyle: const TextStyle(
                            color: AppColors.lightGrey,
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: AppColors.purple,
                          ),
                          suffixIcon: searchQuery.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    searchController.clear();
                                    setState(() => searchQuery = '');
                                    _searchFocus.unfocus();
                                  },
                                  icon: const Icon(Icons.close),
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 17,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 27),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'My Notes',
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              color: AppColors.darkText,
                            ),
                          ),
                        ),
                        Text(
                          '${visibleNotes.length} notes',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      height: 42,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: categories.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 9),
                        itemBuilder: (context, index) {
                          final category = categories[index];
                          final isSelected = selectedCategory == category;
                          return ChoiceChip(
                            label: Text(category),
                            selected: isSelected,
                            onSelected: (_) {
                              _searchFocus.unfocus();
                              setState(() => selectedCategory = category);
                            },
                            showCheckmark: false,
                            selectedColor: AppColors.purple,
                            backgroundColor: Colors.white,
                            side: BorderSide(
                              color: isSelected
                                  ? AppColors.purple
                                  : AppColors.border,
                            ),
                            labelStyle: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.greyText,
                              fontWeight: FontWeight.w600,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 18),
                  ]),
                ),
              ),
              if (visibleNotes.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.search_off_rounded,
                          size: 55,
                          color: AppColors.lightGrey,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'No notes found',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text('Try another search or category.'),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final note = visibleNotes[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: note.color,
                          borderRadius: BorderRadius.circular(21),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(21),
                            onTap: () async {
                              _searchFocus.unfocus();
                              final result = await Navigator.pushNamed(
                                context,
                                '/note_detail',
                                arguments: note,
                              );
                              if (!context.mounted) return;
                              if (result == 'deleted') {
                                setState(() => notes.remove(note));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Note Deleted 🗑️'),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              } else if (result is NoteModel) {
                                final idx = notes.indexOf(note);
                                if (idx != -1)
                                  setState(() => notes[idx] = result);
                              } else {
                                setState(() {});
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Container(
                                    height: 49,
                                    width: 49,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    child: Icon(
                                      note.icon,
                                      color: AppColors.purple,
                                      size: 25,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          note.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.darkText,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          note.desc,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            height: 1.4,
                                            color: Colors.black54,
                                          ),
                                        ),
                                        const SizedBox(height: 9),
                                        Text(
                                          '${note.category} · ${note.date}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Colors.black45,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      setState(
                                        () =>
                                            note.isFavorite = !note.isFavorite,
                                      );
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            note.isFavorite
                                                ? 'Added to Favorites ❤️'
                                                : 'Removed from Favorites',
                                          ),
                                          behavior: SnackBarBehavior.floating,
                                          duration: const Duration(seconds: 1),
                                        ),
                                      );
                                    },
                                    icon: Icon(
                                      note.isFavorite
                                          ? Icons.favorite_rounded
                                          : Icons.favorite_border_rounded,
                                      color: note.isFavorite
                                          ? const Color(0xFFE85D75)
                                          : Colors.black45,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }, childCount: visibleNotes.length),
                  ),
                ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () async {
            _searchFocus.unfocus();
            final result = await Navigator.pushNamed(context, '/create_note');
            if (!mounted) return;
            if (result is NoteModel) setState(() => notes.insert(0, result));
          },
          backgroundColor: AppColors.purple,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add_rounded),
          label: const Text(
            'New Note',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: 0,
          type: BottomNavigationBarType.fixed,
          onTap: _onBottomNavTap,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite_rounded),
              label: 'Favorites',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.folder_rounded),
              label: 'Folders',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today_rounded),
              label: 'Calendar',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
