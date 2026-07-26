# UI/UX Consistency Guide - Hamyar Mobile App

## Design System Status: ✅ ESTABLISHED

The app already has a comprehensive design system in place. This guide ensures consistency across all pages.

## Color Palette
**Primary Brand**: `#166F4E` (Green) - Used for buttons, active states, links  
**Accent**: `#22C55E` (Bright Green) - Success, highlights  
**Background**: `#F1F5F3` (Light neutral)  
**Surface**: `#FFFFFF` (White - cards, input fields)  
**Text Primary**: `#1A2E1F` (Dark navy-green)  
**Text Secondary**: `#3D5C47` (Medium green-gray)  
**Border**: `#E3EBE6` (Light border)  

## Typography
- **Display**: 22px, w800, white (Vazirmatn)
- **Heading**: 20px, w700, white
- **Title**: 16px, w700, navy (page sections)
- **Body**: 14px, w400, text-primary
- **Caption**: 12px, w400, text-secondary
- **Button**: 16px, w700, white
- **Link**: 13px, w500, primary

## Component Standards

### Cards
- **Border Radius**: 16-24px (typically 16px for content cards, 24px for larger containers)
- **Background**: White (#FFFFFF)
- **Shadow**: 4% black with 4px offset, 16px blur
- **Padding**: 16px (content), 12px (compact)
- **Margin**: 0px (inside containers)

### Buttons
- **Elevated Button**: 
  - Background: Primary green
  - Border Radius: 16px
  - Height: 56px
  - Padding: 16px vertical, 24px horizontal
  - Full width when standalone

- **Outlined Button**:
  - Border: 1.5px primary green
  - Border Radius: 14px
  - Height: 52px
  - Padding: 14px vertical, 24px horizontal

- **Text Button**:
  - No background
  - Text color: Primary green
  - Font: 13px, w500

### Input Fields
- **Border Radius**: 14px
- **Background**: Light green variant (`#E6F4EC`)
- **Border**: None (filled style)
- **Focus Border**: 1.5px primary green
- **Height**: 48-56px
- **Padding**: 16px all sides

### AppBar
- **Background**: Transparent (shows page background)
- **Text Color**: Navy (#1A2E1F)
- **Title Size**: 16px, w700
- **Elevation**: 0
- **Centered**: No (left-aligned by default)

### Spacing Standards
- **Page Padding**: 16px horizontal
- **Section Spacing**: 24px vertical
- **Component Spacing**: 12-16px
- **Text Spacing**: 8px between text elements

## Page Structure Pattern
```dart
Scaffold(
  appBar: AppBar(/* transparent, navy text */),
  body: SingleChildScrollView(
    child: Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,  // RTL
        children: [
          // Content here
          SizedBox(height: 24),
        ],
      ),
    ),
  ),
)
```

## Pages Reviewed ✅
- ✅ home_page.dart - Follows design system
- ✅ profile_page.dart - Consistent cards and spacing
- ✅ wallet_page.dart - Follows button and card styles
- ✅ settings_page.dart - Clean menu layout with AppBar
- ✅ request_detail_page.dart - Consistent card styling
- ✅ map_picker_page.dart - Integrated with theme

## Consistency Checklist
- [x] Color palette defined in `app_colors.dart`
- [x] Typography styles in `app_typography.dart`
- [x] Theme data in `app_theme.dart`
- [x] Button styles unified (elevated, outlined, text)
- [x] Card styling consistent (shadow, radius, spacing)
- [x] Input decoration consistent
- [x] AppBar styling standardized
- [x] Spacing values consistent (12, 16, 24)
- [x] RTL layout handling global
- [x] Shadows applied consistently

## Implementation Notes
- **All new pages** should use predefined TextStyle constants from `AppTypography`
- **All cards** should use `BoxDecoration` with consistent `borderRadius: 16` and `cardShadow`
- **All buttons** should use Material buttons (Elevated, Outlined, Text) for theme consistency
- **Spacing** should use standard values: 4, 8, 12, 16, 24, 32
- **RTL** is handled globally via `Directionality` wrapper - no per-widget overrides

## What's Not Needed
- Additional color definitions
- New typography styles
- Custom button implementations (use Material buttons)
- Per-widget RTL configuration
- Custom shadows (use predefined `cardShadow`)

## Future Enhancements
- Animated transitions between pages (when navigation changes)
- Consistent loading states (skeleton screens)
- Gesture feedback (haptics on button press)
- Dark mode support (future, not currently planned)
