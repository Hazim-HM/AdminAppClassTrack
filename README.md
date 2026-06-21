# 🎓 University Admin Panel - Flutter Application

A modern, feature-rich Flutter application for managing university data including students, faculty members, teaching assistants, courses, and departments. Built with Flutter & Supabase, following MVVM architecture with clean code principles.

---

## ✨ Features

### 📊 Dashboard
- **Dynamic Statistics**: Real-time counts for all entities (Students, Faculty, TAs, Courses, Departments)
- **Modern Card Layout**: Beautiful gradient cards with animated interactions
- **Pull to Refresh**: Update dashboard counts on demand

### 👨‍🎓 Student Management
- **Smart Registration**: Choose between NewComer (fresh students) or Transferred students
- **Auto-Generated IDs**: Format `CMP-XXXXXX-FYYYY` (e.g., CMP-100990-F2026)
- **Auto-Generated Emails**: Format `firstname.numericid@cs.mti.edu.eg`
- **Smart Defaults**: 
  - NewComer: Level 1, Current Year, Major "ALL"
  - Transferred: Manual entry for all fields
- **Search & Filter**: Quick search by name, ID, or email
- **CRUD Operations**: Create, Read, Update, Delete with validation

### 👨‍🏫 Faculty Management
- **Auto-Generated Emails**: Format `drfirstname@cs.mti.edu.eg`
- **Title Recognition**: Skips titles (Prof., Dr.) when generating emails
- **SSN Validation**: 14-digit SSN with validation
- **Department Association**: Dropdown selection for department code
- **Full CRUD**: Complete management with modern UI

### 👨‍💼 Teaching Assistant (TA) Management
- **Auto-Generated Emails**: Format `firstname.secondname@cs.mti.edu.eg`
- **SSN Management**: Editable 14-digit SSN
- **Department Selection**: Dropdown for department code
- **Modern Interface**: Consistent with overall design system

### 📚 Course Management
- **Smart Department Selection**: Auto-selects department based on course code prefix:
  - CS → Computer Science
  - IS → Information Systems
  - AI → Artificial Intelligence
  - BS → Basic Sciences
- **Credit Hours Dropdown**: Choose between 3 or 6 credit hours
- **Lab Indicator**: Toggle for lab availability

### 🏢 Department Management
- **Department Code Dropdown**: CS, IS, AI, BS
- **Head of Department**: Dropdown of professors only (filtered from faculty)
- **Code Cannot Be Edited**: Department code is fixed after creation
- **Full Information**: Title, code, and head management

### 📈 Analytics Screen
- **Student Distribution by Level**: Visual breakdown of students across all academic levels
- **Student Distribution by Major**: Count of students in CS, IS, and ALL majors
- **Overview Cards**: Total counts with gradient backgrounds
- **Refresh Capability**: Pull to refresh analytics data

---

## 🛠️ Technologies Used

- **Flutter SDK**: ^3.5.0
- **Dart**: ^3.5.0
- **State Management**: Flutter Bloc (Cubit Pattern)
- **Backend**: Supabase (PostgreSQL Database + Auth)
- **UI Components**: Material Design 3
- **Fonts**: Google Fonts (Poppins)
- **Architecture**: MVVM (Model-View-ViewModel)

### Key Dependencies
```yaml
dependencies:
  flutter_bloc: ^8.1.6
  equatable: ^2.0.5
  supabase_flutter: ^2.6.0
  google_fonts: ^6.2.1
```

---

## 📁 Project Structure

```
lib/
├── core/                      # Core utilities and constants
│   ├── app_colors.dart       # Color palette and gradients
│   ├── app_dimensions.dart   # Spacing and sizing constants
│   ├── app_text_styles.dart  # Typography system
│   ├── app_themes.dart       # Theme configuration
│   └── constants.dart        # App-wide constants
│
├── models/                    # Data models
│   └── models.dart           # Student, Faculty, TA, Course, Department
│
├── cubit/                     # State management (Cubit)
│   ├── students_cubit.dart
│   ├── faculty_cubit.dart
│   ├── ta_cubit.dart
│   ├── courses_cubit.dart
│   └── departments_cubit.dart
│
├── repositories/              # Data layer (Repository Pattern)
│   ├── student_repository.dart
│   ├── faculty_repository.dart
│   ├── ta_repository.dart
│   ├── course_repository.dart
│   └── department_repository.dart
│
├── services/                  # Business logic layer
│   ├── student_service.dart
│   ├── faculty_service.dart
│   ├── ta_service.dart
│   ├── course_service.dart
│   └── department_service.dart
│
├── screens/                   # UI screens
│   ├── home_screen.dart      # Dashboard
│   ├── students_screen.dart
│   ├── faculty_screen.dart
│   ├── ta_screen.dart
│   ├── courses_screen.dart
│   ├── departments_screen.dart
│   └── analytics_screen.dart
│
├── widgets/                   # Reusable widgets
│   ├── forms/                # Form dialogs
│   │   ├── student_form_dialog.dart
│   │   ├── faculty_form_dialog.dart
│   │   ├── ta_form_dialog.dart
│   │   ├── course_form_dialog.dart
│   │   └── department_form_dialog.dart
│   ├── screens/              # Screen-specific widgets
│   │   ├── student_card.dart
│   │   ├── faculty_card.dart
│   │   ├── ta_card.dart
│   │   ├── course_card.dart
│   │   ├── department_card.dart
│   │   ├── loading_state_widget.dart
│   │   ├── error_state_widget.dart
│   │   ├── empty_state_widget.dart
│   │   └── delete_confirmation_dialog.dart
│   ├── common_form_fields.dart
│   ├── form_dialog_header.dart
│   ├── form_dialog_actions.dart
│   ├── dashboard_card.dart
│   ├── dashboard_header.dart
│   └── search_bar_widget.dart
│
├── utils/                     # Utilities
│   └── email_generator.dart  # Email generation logic
│
└── main.dart                  # App entry point
```

---

## 🗄️ Database Schema

### Tables

#### Student
- `studentid` (PK, String): Format CMP-XXXXXX-FYYYY
- `fullname` (String, required)
- `email` (String)
- `entryyear` (String)
- `major` (String): CS, IS, or ALL
- `academiclevel` (Integer): 1-4
- `totalcredithoursearned` (Integer)

#### Faculty
- `facultysnn` (PK, String): 14-digit SSN
- `fullname` (String, required)
- `email` (String)
- `depcode` (String, FK): References Department

#### TA (Teaching Assistant)
- `tasnn` (PK, String): 14-digit SSN
- `fullname` (String, required)
- `email` (String)
- `depcode` (String, FK): References Department

#### Course
- `coursecode` (PK, String)
- `coursename` (String, required)
- `credithours` (Integer): 3 or 6
- `haslab` (String): YES or NO
- `depcode` (String, FK): References Department

#### Department
- `depcode` (PK, String): CS, IS, AI, BS
- `title` (String, required)
- `headofdepartment` (String, FK): References Faculty(facultysnn)

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (^3.5.0 or higher)
- Dart SDK (^3.5.0 or higher)
- A code editor (VS Code, Android Studio, or IntelliJ)
- Supabase account (for backend)

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd admin_no_auth
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Supabase**
   
   Copy the example constants file and add your Supabase credentials:
   ```bash
   cp lib/core/constants.dart.example lib/core/constants.dart
   ```
   
   Then update `lib/core/constants.dart` with your Supabase credentials:
   ```dart
   const String supabaseUrl = 'YOUR_SUPABASE_URL';
   const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
   ```
   
   **Note**: The `constants.dart` file is excluded from git for security reasons. Use the `.example` file as a template.

4. **Run the app**
   ```bash
   flutter run
   ```

---

## 📝 Email Format Rules

### Student Email
- **Format**: `firstname.numericid@cs.mti.edu.eg`
- **Example**: 
  - Name: "Ahmed Ali Mahmoud"
  - ID: "CMP-100990-F2026"
  - Email: `ahmed.100990@cs.mti.edu.eg`

### Faculty Email
- **Format**: `drfirstname@cs.mti.edu.eg`
- **Example**: 
  - Name: "Prof. Dr. Hanafy Mahmoud"
  - Email: `drhanafy@cs.mti.edu.eg`
- **Note**: Automatically skips titles (Prof., Dr.)

### TA Email
- **Format**: `firstname.secondname@cs.mti.edu.eg`
- **Example**: 
  - Name: "Ahmed Rashad Mohamed"
  - Email: `ahmed.rashad@cs.mti.edu.eg`

---

## 🎨 Design System

### Color Palette
- **Primary Blue**: `#4A90E2` - Used for primary actions and accents
- **Secondary Purple**: `#9B59B6` - For secondary elements
- **Accent Green**: `#27AE60` - Success messages
- **Accent Red**: `#E74C3C` - Errors and delete actions
- **Background Light**: `#F8F9FA` - App background

### Typography
- **Font Family**: Poppins (Google Fonts)
- **Heading Large**: 32px, Bold
- **Heading Medium**: 24px, Semi-Bold
- **Body**: 16px, Regular
- **Caption**: 14px, Regular

---

## 🧪 Features in Detail

### Smart Student Registration

When adding a new student, the system presents two options:

1. **NewComer (Fresh Student)**
   - Automatically sets Level to 1
   - Sets Entry Year to current year
   - Sets Major to "ALL" (General/Undecided)
   - Generates unique Student ID

2. **Transferred Student**
   - Allows manual entry for all fields
   - Suitable for students transferring from other institutions
   - Generates unique Student ID

### Automatic Email Generation

All emails are generated automatically based on names and IDs:
- Updates in real-time as you type
- Cannot be manually edited
- Follows university email format standards
- Titles (Prof., Dr.) are automatically filtered out

### Validation Rules

- **SSN**: Exactly 14 digits
- **Academic Level**: Must be 1, 2, 3, or 4
- **Names**: Cannot be empty or whitespace only
- **Department Code**: Must be selected from dropdown
- **Credit Hours**: Must be 3 or 6

---

## 📱 Screens Overview

### 1. Home (Dashboard)
- Quick navigation cards for all entities
- Real-time count display
- Pull-to-refresh functionality

### 2. Students Screen
- List of all students with search
- Add new student (NewComer/Transferred)
- Edit and delete operations
- Animated card layout

### 3. Faculty Screen
- List of faculty members
- Add/Edit/Delete operations
- Professor filtering for department heads

### 4. Teaching Assistants Screen
- TA list with full details
- Complete CRUD operations
- Department association

### 5. Courses Screen
- Course catalog
- Smart department selection
- Lab indicator

### 6. Departments Screen
- Department management
- Professor-only head selection
- Department code dropdown

### 7. Analytics Screen
- Student level distribution
- Student major breakdown
- Overview statistics

---

## 🔒 Data Validation

The application includes comprehensive validation:

- ✅ Required field checks
- ✅ Format validation (SSN, emails)
- ✅ Range validation (academic levels)
- ✅ Unique constraint handling
- ✅ Foreign key relationship validation

---

## 🐛 Known Issues

None at the moment. All previous issues have been resolved.

---

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

## 📄 License

This project is for educational purposes as part of university administration system.

---

## 👥 Authors

Developed for university administration and student management.

---

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Supabase for the backend infrastructure
- Material Design for UI components
- Google Fonts for typography

---

## 📞 Support

For support, please open an issue in the repository or contact the development team.

---

**Made with ❤️ using Flutter**
