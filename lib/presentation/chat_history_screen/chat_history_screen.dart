import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/conversation_card_widget.dart';
import './widgets/empty_state_widget.dart';
import './widgets/filter_tabs_widget.dart';
import './widgets/search_bar_widget.dart';

class ChatHistoryScreen extends StatefulWidget {
  const ChatHistoryScreen({super.key});

  @override
  State<ChatHistoryScreen> createState() => _ChatHistoryScreenState();
}

class _ChatHistoryScreenState extends State<ChatHistoryScreen>
    with TickerProviderStateMixin {
  late ScrollController _scrollController;
  late AnimationController _refreshController;
  String _searchQuery = '';
  String _selectedFilter = 'all';
  bool _isLoading = false;
  bool _isRefreshing = false;
  final int _currentPage = 1;
  final int _itemsPerPage = 10;

  // Mock data for conversations
  final List<Map<String, dynamic>> _allConversations = [
    {
      'id': '1',
      'subject': 'Mathematics',
      'title': 'Quadratic Equations Help',
      'date': DateTime.now().subtract(const Duration(hours: 2)),
      'messageCount': 15,
      'lastMessage':
          'Thank you for explaining the discriminant formula. Now I understand how to determine the nature of roots.',
      'isPinned': true,
      'isBookmarked': true,
      'isArchived': false,
    },
    {
      'id': '2',
      'subject': 'Physics',
      'title': 'Newton\'s Laws of Motion',
      'date': DateTime.now().subtract(const Duration(days: 1)),
      'messageCount': 23,
      'lastMessage':
          'The third law makes sense now - for every action, there is an equal and opposite reaction.',
      'isPinned': false,
      'isBookmarked': true,
      'isArchived': false,
    },
    {
      'id': '3',
      'subject': 'Chemistry',
      'title': 'Organic Chemistry Basics',
      'date': DateTime.now().subtract(const Duration(days: 2)),
      'messageCount': 31,
      'lastMessage':
          'Could you explain the difference between alkanes and alkenes again?',
      'isPinned': false,
      'isBookmarked': false,
      'isArchived': false,
    },
    {
      'id': '4',
      'subject': 'History',
      'title': 'World War II Timeline',
      'date': DateTime.now().subtract(const Duration(days: 3)),
      'messageCount': 18,
      'lastMessage':
          'The causes of WWII are complex, involving political, economic, and social factors.',
      'isPinned': true,
      'isBookmarked': false,
      'isArchived': false,
    },
    {
      'id': '5',
      'subject': 'English',
      'title': 'Shakespeare Analysis',
      'date': DateTime.now().subtract(const Duration(days: 5)),
      'messageCount': 27,
      'lastMessage':
          'The themes in Hamlet reflect the human condition and moral complexity.',
      'isPinned': false,
      'isBookmarked': true,
      'isArchived': false,
    },
    {
      'id': '6',
      'subject': 'Biology',
      'title': 'Cell Structure and Function',
      'date': DateTime.now().subtract(const Duration(days: 7)),
      'messageCount': 22,
      'lastMessage':
          'Mitochondria are indeed the powerhouse of the cell, producing ATP through cellular respiration.',
      'isPinned': false,
      'isBookmarked': false,
      'isArchived': false,
    },
    {
      'id': '7',
      'subject': 'Computer Science',
      'title': 'Data Structures Explained',
      'date': DateTime.now().subtract(const Duration(days: 10)),
      'messageCount': 35,
      'lastMessage':
          'Arrays vs linked lists - each has its advantages depending on the use case.',
      'isPinned': false,
      'isBookmarked': false,
      'isArchived': false,
    },
    {
      'id': '8',
      'subject': 'Geography',
      'title': 'Climate Change Effects',
      'date': DateTime.now().subtract(const Duration(days: 14)),
      'messageCount': 19,
      'lastMessage':
          'The greenhouse effect is natural, but human activities have intensified it significantly.',
      'isPinned': false,
      'isBookmarked': true,
      'isArchived': false,
    },
  ];

  List<Map<String, dynamic>> _filteredConversations = [];
  List<String> _availableSubjects = [];

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _refreshController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _scrollController.addListener(_onScroll);
    _initializeData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _refreshController.dispose();
    super.dispose();
  }

  void _initializeData() {
    _filteredConversations = List.from(_allConversations);
    _availableSubjects = _allConversations
        .map((conv) => conv['subject'] as String)
        .toSet()
        .toList();
    _sortConversations();
  }

  void _sortConversations() {
    _filteredConversations.sort((a, b) {
      // Pinned conversations first
      if (a['isPinned'] && !b['isPinned']) return -1;
      if (!a['isPinned'] && b['isPinned']) return 1;

      // Then by date (most recent first)
      return (b['date'] as DateTime).compareTo(a['date'] as DateTime);
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreConversations();
    }
  }

  Future<void> _loadMoreConversations() async {
    if (_isLoading) return;

    setState(() => _isLoading = true);

    // Simulate API call
    await Future.delayed(const Duration(milliseconds: 1500));

    setState(() => _isLoading = false);
  }

  Future<void> _refreshConversations() async {
    if (_isRefreshing) return;

    setState(() => _isRefreshing = true);
    _refreshController.forward();

    // Haptic feedback
    HapticFeedback.lightImpact();

    // Simulate API call
    await Future.delayed(const Duration(milliseconds: 2000));

    _refreshController.reverse();
    setState(() => _isRefreshing = false);
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      _applyFilters();
    });
  }

  void _onClearSearch() {
    setState(() {
      _searchQuery = '';
      _applyFilters();
    });
  }

  void _onFilterChanged(String filter) {
    setState(() {
      _selectedFilter = filter;
      _applyFilters();
    });
  }

  void _applyFilters() {
    List<Map<String, dynamic>> filtered = List.from(_allConversations);

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((conv) {
        final title = (conv['title'] as String).toLowerCase();
        final subject = (conv['subject'] as String).toLowerCase();
        final lastMessage = (conv['lastMessage'] as String).toLowerCase();
        final query = _searchQuery.toLowerCase();

        return title.contains(query) ||
            subject.contains(query) ||
            lastMessage.contains(query);
      }).toList();
    }

    // Apply category filter
    switch (_selectedFilter) {
      case 'recent':
        filtered = filtered.where((conv) {
          final date = conv['date'] as DateTime;
          return DateTime.now().difference(date).inDays <= 7;
        }).toList();
        break;
      case 'bookmarked':
        filtered =
            filtered.where((conv) => conv['isBookmarked'] == true).toList();
        break;
      case 'pinned':
        filtered = filtered.where((conv) => conv['isPinned'] == true).toList();
        break;
      default:
        if (_selectedFilter != 'all' &&
            _availableSubjects.contains(_selectedFilter.toLowerCase())) {
          filtered = filtered
              .where((conv) =>
                  (conv['subject'] as String).toLowerCase() ==
                  _selectedFilter.toLowerCase())
              .toList();
        }
    }

    _filteredConversations = filtered;
    _sortConversations();
  }

  void _onConversationTap(Map<String, dynamic> conversation) {
    Navigator.pushNamed(context, '/main-chat-interface',
        arguments: conversation);
  }

  void _onPinConversation(Map<String, dynamic> conversation) {
    setState(() {
      final index = _allConversations
          .indexWhere((conv) => conv['id'] == conversation['id']);
      if (index != -1) {
        _allConversations[index]['isPinned'] =
            !_allConversations[index]['isPinned'];
        _applyFilters();
      }
    });

    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          conversation['isPinned']
              ? 'Conversation unpinned'
              : 'Conversation pinned',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _onShareConversation(Map<String, dynamic> conversation) {
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sharing "${conversation['title']}"'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _onDeleteConversation(Map<String, dynamic> conversation) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Conversation'),
        content:
            Text('Are you sure you want to delete "${conversation['title']}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _allConversations
                    .removeWhere((conv) => conv['id'] == conversation['id']);
                _applyFilters();
              });
              Navigator.pop(context);
              HapticFeedback.lightImpact();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Conversation deleted'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: Text(
              'Delete',
              style: TextStyle(color: AppTheme.lightTheme.colorScheme.error),
            ),
          ),
        ],
      ),
    );
  }

  void _onArchiveConversation(Map<String, dynamic> conversation) {
    setState(() {
      final index = _allConversations
          .indexWhere((conv) => conv['id'] == conversation['id']);
      if (index != -1) {
        _allConversations[index]['isArchived'] = true;
        _applyFilters();
      }
    });

    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Conversation archived'),
        duration: const Duration(seconds: 2),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            setState(() {
              final index = _allConversations
                  .indexWhere((conv) => conv['id'] == conversation['id']);
              if (index != -1) {
                _allConversations[index]['isArchived'] = false;
                _applyFilters();
              }
            });
          },
        ),
      ),
    );
  }

  void _onRenameConversation(Map<String, dynamic> conversation) {
    final TextEditingController controller =
        TextEditingController(text: conversation['title']);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename Conversation'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Conversation Title',
            border: OutlineInputBorder(),
          ),
          maxLength: 50,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                setState(() {
                  final index = _allConversations
                      .indexWhere((conv) => conv['id'] == conversation['id']);
                  if (index != -1) {
                    _allConversations[index]['title'] = controller.text.trim();
                    _applyFilters();
                  }
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Conversation renamed'),
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            },
            child: const Text('Rename'),
          ),
        ],
      ),
    );
  }

  void _onExportConversation(Map<String, dynamic> conversation) {
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Exporting "${conversation['title']}" as PDF'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _onAddToStudyPlan(Map<String, dynamic> conversation) {
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added "${conversation['title']}" to study plan'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _onStartLearning() {
    Navigator.pushNamed(context, '/main-chat-interface');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Chat History',
          style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppTheme.lightTheme.colorScheme.surface,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () =>
                Navigator.pushNamed(context, '/profile-settings-screen'),
            icon: CustomIconWidget(
              iconName: 'person',
              color: AppTheme.textPrimaryLight,
              size: 6.w,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Sticky header with search and filters
          Container(
            color: AppTheme.lightTheme.colorScheme.surface,
            child: Column(
              children: [
                SearchBarWidget(
                  onSearchChanged: _onSearchChanged,
                  onClearSearch: _onClearSearch,
                  searchQuery: _searchQuery,
                ),
                FilterTabsWidget(
                  selectedFilter: _selectedFilter,
                  onFilterChanged: _onFilterChanged,
                  subjects: _availableSubjects,
                ),
              ],
            ),
          ),

          // Main content
          Expanded(
            child: _filteredConversations.isEmpty
                ? EmptyStateWidget(onStartLearning: _onStartLearning)
                : RefreshIndicator(
                    onRefresh: _refreshConversations,
                    color: AppTheme.lightTheme.colorScheme.primary,
                    child: ListView.builder(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount:
                          _filteredConversations.length + (_isLoading ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == _filteredConversations.length) {
                          return Container(
                            padding: EdgeInsets.all(4.w),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: AppTheme.lightTheme.colorScheme.primary,
                              ),
                            ),
                          );
                        }

                        final conversation = _filteredConversations[index];
                        return ConversationCardWidget(
                          conversation: conversation,
                          onTap: () => _onConversationTap(conversation),
                          onPin: () => _onPinConversation(conversation),
                          onShare: () => _onShareConversation(conversation),
                          onDelete: () => _onDeleteConversation(conversation),
                          onArchive: () => _onArchiveConversation(conversation),
                          onRename: () => _onRenameConversation(conversation),
                          onExport: () => _onExportConversation(conversation),
                          onAddToStudyPlan: () =>
                              _onAddToStudyPlan(conversation),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),

      // Floating action button for new conversation
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _onStartLearning,
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
        foregroundColor: AppTheme.lightTheme.colorScheme.onPrimary,
        icon: CustomIconWidget(
          iconName: 'add',
          color: AppTheme.lightTheme.colorScheme.onPrimary,
          size: 6.w,
        ),
        label: Text(
          'New Chat',
          style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
