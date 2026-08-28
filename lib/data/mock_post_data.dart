// Mock "posts" dataset. Mirrors the shape PostModel.fromJson expects, and is
// paginated by PostService the same way https://dummyjson.com/posts is:
// { posts: [...], total, skip, limit }.

const List<String> _mockPublishers = [
  'John Doe',
  'Sarah Connor',
  'Michael Lee',
  'Ava Brown',
  'Daniel Kim',
  'Olivia Smith',
];

const List<String> _mockHeadings = [
  '10 Tips for Better iOS Development',
  'Understanding Flutter State Management',
  'The Future of Renewable Energy',
  'How AI Is Reshaping Journalism',
  'A Guide to Remote Team Culture',
  'Top 5 Frameworks for Cross-Platform Apps',
];

const List<String> _mockContents = [
  'Learn how to implement SwiftData in your iOS applications with practical examples...',
  'A deep dive into Provider, Riverpod, and Bloc, and when to reach for each one...',
  'Solar and wind adoption is accelerating faster than most forecasts predicted...',
  'Newsrooms are experimenting with AI tools for drafting, summarizing, and fact-checking...',
  'Distributed teams need more than video calls to stay connected and productive...',
  'Comparing Flutter, React Native, and Kotlin Multiplatform for your next project...',
];

final DateTime _mockNow = DateTime.now();

/// 24 mock posts with staggered `publishedAt` timestamps (minutes to weeks
/// old) so RecentPostCard's relative-time formatting has real variety to show.
final List<Map<String, dynamic>> mockPostsData = List.generate(24, (index) {
  return {
    'id': index + 1,
    'icon': '📖',
    'postHeading': _mockHeadings[index % _mockHeadings.length],
    'postContent': _mockContents[index % _mockContents.length],
    'publisherName': _mockPublishers[index % _mockPublishers.length],
    'likes': '${(index * 7 + 12) % 250}',
    'comments': '${(index * 3 + 2) % 60}',
    'publishedAt': _mockNow.subtract(Duration(minutes: index * 137 + 5)).toIso8601String(),
    'isFeatured': index % 5 == 0,
  };
});
