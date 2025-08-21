# 📱 Flutter Task Planner App

A modern, feature-rich task management application built with Flutter that helps you organize your life efficiently. This app combines beautiful UI design with powerful task management capabilities.

## ✨ Features

### 🎯 Task Management
- **Smart Task Creation**: Create tasks with titles, descriptions, due dates, priorities, and tags
- **Priority System**: 4 priority levels (Low, Medium, High, Urgent) with color coding
- **Task Status**: Mark tasks as todo or completed with visual indicators
- **Rich Task Details**: Add descriptions, due dates, priority levels, and custom tags

### 📋 Kanban-Style Boards
- **Important Board**: High and urgent priority tasks automatically appear here
- **Today Board**: Tasks due today are automatically organized
- **Upcoming Board**: Future tasks and lower priority items
- **Completed Board**: All completed tasks in one organized view

### 🗓️ Calendar Integration
- **Multiple View Modes**: Month, Week, and Day views
- **Date Navigation**: Easy navigation between dates with "Go to Today" functionality
- **Task Scheduling**: Visual representation of tasks on calendar
- **Smart Date Handling**: Automatic task organization based on due dates

### 🔍 Search & Organization
- **Real-time Search**: Search through all tasks by title, description, or tags
- **Smart Filtering**: Filter tasks by priority, status, and due dates
- **Tag System**: Organize tasks with custom tags for better categorization

### 🎨 Modern UI/UX
- **Beautiful Design**: Clean, modern interface with smooth animations
- **Responsive Layout**: Adapts to different screen sizes and orientations
- **Drag & Drop**: Intuitive task movement between boards
- **Visual Feedback**: Hover effects, shadows, and smooth transitions

### 💾 Data Persistence
- **Local Storage**: Tasks and boards are saved locally
- **Cache Management**: Efficient data caching for better performance
- **Data Persistence**: Your tasks survive app restarts

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.0 or higher)
- Dart SDK
- Android Studio / VS Code
- Android Emulator or iOS Simulator

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/flutter-planner.git
   cd flutter-planner
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

## 🏗️ Architecture

### State Management
- **Riverpod**: Modern state management solution for Flutter
- **Provider Pattern**: Clean separation of concerns
- **Reactive UI**: Automatic UI updates when data changes

### Project Structure
```
lib/
├── models/           # Data models (Task, TaskBoard, etc.)
├── providers/        # Riverpod providers and state management
├── services/         # Business logic and data operations
├── widgets/          # Reusable UI components
├── pages/           # Main app screens
└── main.dart        # App entry point
```

### Key Components

#### Task Service
- **Task CRUD Operations**: Create, read, update, delete tasks
- **Smart Board Assignment**: Automatic task organization based on properties
- **Board Management**: Handle task movement between boards
- **Data Persistence**: Local storage and caching

#### Task Providers
- **State Management**: Riverpod providers for reactive UI
- **Task Operations**: Handle all task-related state changes
- **Board Operations**: Manage task board state and updates

#### UI Widgets
- **TaskBoardWidget**: Main board display with drag & drop
- **TaskCard**: Individual task display with actions
- **CalendarWidget**: Calendar view with task integration
- **AddTaskDialog**: Task creation interface

## 🔧 Technical Implementation

### Smart Task Assignment Logic
The app intelligently assigns tasks to appropriate boards:

```dart
void _assignTaskToBoard(Task task) {
  if (task.isDueToday) {
    _addTaskToBoardById(task.id, 'today');
  } else if (task.priority == TaskPriority.high || 
             task.priority == TaskPriority.urgent) {
    _addTaskToBoardById(task.id, 'important');
  } else if (task.dueDate != null && 
             task.dueDate!.isAfter(DateTime.now())) {
    _addTaskToBoardById(task.id, 'upcoming');
  } else {
    _addTaskToBoardById(task.id, 'upcoming');
  }
}
```

### Drag & Drop Implementation
- **DragTarget**: Receives tasks from other boards
- **Draggable**: Makes tasks movable between boards
- **Visual Feedback**: Shows drop zones and acceptance states

### Calendar Integration
- **Date Providers**: Riverpod providers for date state management
- **View Mode Switching**: Seamless transition between calendar views
- **Task Rendering**: Visual representation of tasks on calendar

## 🎨 UI/UX Features

### Design Principles
- **Material Design**: Follows Google's Material Design guidelines
- **Consistent Spacing**: Uniform padding and margins throughout
- **Color Coding**: Priority-based color system for quick recognition
- **Typography**: Clear, readable text hierarchy

### Responsive Design
- **Adaptive Layout**: Works on phones, tablets, and desktop
- **Orientation Support**: Portrait and landscape modes
- **Screen Size Adaptation**: Responsive grid layouts

### Interactive Elements
- **Hover Effects**: Subtle animations on interactive elements
- **Touch Feedback**: Visual feedback for all touch interactions
- **Smooth Transitions**: Animated state changes and navigation

## 📱 Platform Support

- **Android**: Full support with native Android features
- **iOS**: Complete iOS compatibility
- **Web**: Responsive web application
- **Desktop**: Windows, macOS, and Linux support

## 🔮 Future Enhancements

- **Cloud Sync**: Google Drive, iCloud, or custom backend integration
- **Team Collaboration**: Shared boards and task assignment
- **Advanced Analytics**: Task completion statistics and productivity insights
- **Custom Themes**: Dark mode and customizable color schemes
- **Notifications**: Due date reminders and push notifications
- **Offline Support**: Enhanced offline functionality

## 🤝 Contributing

We welcome contributions! Here's how you can help:

1. **Fork the repository**
2. **Create a feature branch**: `git checkout -b feature/amazing-feature`
3. **Commit your changes**: `git commit -m 'Add amazing feature'`
4. **Push to the branch**: `git push origin feature/amazing-feature`
5. **Open a Pull Request**

### Development Guidelines
- Follow Flutter best practices
- Maintain consistent code style
- Add tests for new features
- Update documentation as needed

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- **Flutter Team**: For the amazing framework
- **Riverpod**: For excellent state management
- **Material Design**: For design inspiration
- **Open Source Community**: For continuous improvement

## 📞 Support

If you have any questions or need help:

- **Issues**: Create an issue on GitHub
- **Discussions**: Join our GitHub discussions
- **Email**: Contact us at support@example.com

---

**Built with ❤️ using Flutter**

*This app demonstrates modern Flutter development practices, clean architecture, and beautiful UI design. Perfect for learning Flutter or as a production-ready task management solution.*
