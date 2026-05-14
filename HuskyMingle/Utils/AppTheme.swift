import SwiftUI
import UIKit

// MARK: - AppTheme
//
// Single source of truth for the HuskyMingle visual identity.
// Colors, type scale, spacing, radius, shadow, and the common
// view modifiers + the in-app brand mark all live here.

enum AppTheme {

    // MARK: Colors

    enum Colors {
        // Brand
        static let primary       = Color(red: 139/255, green: 0/255,   blue: 0/255)    // huskyRed  #8B0000
        static let primaryDark   = Color(red: 74/255,  green: 0/255,   blue: 0/255)    // deep red  #4A0000
        static let gold          = Color(red: 255/255, green: 215/255, blue: 0/255)    // husky gold #FFD700
        static let coral         = Color(red: 200/255, green: 30/255,  blue: 30/255)   // warm red

        // Semantic
        static let success       = Color(red: 0.06, green: 0.72, blue: 0.51)
        static let warning       = Color(red: 0.95, green: 0.62, blue: 0.07)
        static let info          = Color(red: 0.05, green: 0.64, blue: 0.91)

        // Surfaces
        static let surface           = Color(UIColor.systemBackground)
        static let surfaceSecondary  = Color(UIColor.secondarySystemBackground)
        static let surfaceTertiary   = Color(UIColor.tertiarySystemBackground)

        // Text
        static let textPrimary   = Color(UIColor.label)
        static let textSecondary = Color(UIColor.secondaryLabel)
        static let textTertiary  = Color(UIColor.tertiaryLabel)

        // Subtle red wash for chips/tags/badges
        static let primarySoft   = primary.opacity(0.10)

        // Gradients
        static let brandGradient = LinearGradient(
            colors: [primary, primaryDark],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )
        static let goldGradient = LinearGradient(
            colors: [gold, coral],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )
        static let cardOverlay = LinearGradient(
            colors: [Color.white.opacity(0.0), Color.black.opacity(0.55)],
            startPoint: .top, endPoint: .bottom
        )
    }

    // MARK: Fonts

    enum Fonts {
        static func largeTitle(_ weight: Font.Weight = .bold) -> Font {
            .system(size: 34, weight: weight, design: .rounded)
        }
        static func title(_ weight: Font.Weight = .bold) -> Font {
            .system(size: 28, weight: weight, design: .rounded)
        }
        static func title2(_ weight: Font.Weight = .semibold) -> Font {
            .system(size: 22, weight: weight, design: .rounded)
        }
        static func title3(_ weight: Font.Weight = .semibold) -> Font {
            .system(size: 20, weight: weight, design: .rounded)
        }
        static func headline(_ weight: Font.Weight = .semibold) -> Font {
            .system(size: 17, weight: weight)
        }
        static func body(_ weight: Font.Weight = .regular) -> Font {
            .system(size: 17, weight: weight)
        }
        static func callout(_ weight: Font.Weight = .regular) -> Font {
            .system(size: 16, weight: weight)
        }
        static func subheadline(_ weight: Font.Weight = .regular) -> Font {
            .system(size: 15, weight: weight)
        }
        static func footnote(_ weight: Font.Weight = .regular) -> Font {
            .system(size: 13, weight: weight)
        }
        static func caption(_ weight: Font.Weight = .regular) -> Font {
            .system(size: 12, weight: weight)
        }
        static func caption2(_ weight: Font.Weight = .regular) -> Font {
            .system(size: 11, weight: weight)
        }
    }

    // MARK: Spacing — 4 / 8 / 12 / 16 / 20 / 24 / 32 / 48

    enum Spacing {
        static let xxs:  CGFloat = 4
        static let xs:   CGFloat = 8
        static let sm:   CGFloat = 12
        static let md:   CGFloat = 16
        static let lg:   CGFloat = 20
        static let xl:   CGFloat = 24
        static let xxl:  CGFloat = 32
        static let xxxl: CGFloat = 48
    }

    // MARK: Radius

    enum Radius {
        static let sm:   CGFloat = 8
        static let md:   CGFloat = 12
        static let lg:   CGFloat = 16
        static let xl:   CGFloat = 20
        static let pill: CGFloat = 999
    }

    // MARK: Shadows

    enum Shadow {
        static let card  = (color: Color.black.opacity(0.08), radius: CGFloat(8),  x: CGFloat(0), y: CGFloat(4))
        static let float = (color: Color.black.opacity(0.14), radius: CGFloat(16), x: CGFloat(0), y: CGFloat(8))
        static let brand = (color: Colors.primary.opacity(0.30), radius: CGFloat(12), x: CGFloat(0), y: CGFloat(6))
    }
}

// MARK: - Back-compat shortcuts
//
// The legacy `Color.huskyRed`, `Color.huskyGold`, `Color.huskyRedSoft`, `Spacing`, and `Radius`
// references littering the views are kept working by aliasing into the new namespace.

extension Color {
    static let huskyRed     = AppTheme.Colors.primary
    static let huskyGold    = AppTheme.Colors.gold
    static let huskyRedSoft = AppTheme.Colors.primarySoft
}

enum Spacing {
    static let xs:  CGFloat = AppTheme.Spacing.xxs
    static let s:   CGFloat = AppTheme.Spacing.xs
    static let sm:  CGFloat = AppTheme.Spacing.sm
    static let m:   CGFloat = AppTheme.Spacing.md
    static let ml:  CGFloat = AppTheme.Spacing.lg
    static let l:   CGFloat = AppTheme.Spacing.xl
    static let xl:  CGFloat = AppTheme.Spacing.xxl
    static let xxl: CGFloat = AppTheme.Spacing.xxxl
}

enum Radius {
    static let chip:   CGFloat = AppTheme.Radius.sm
    static let button: CGFloat = AppTheme.Radius.lg - 4   // 14
    static let card:   CGFloat = AppTheme.Radius.lg - 2   // 14
    static let pill:   CGFloat = 20
}

// MARK: - View Modifiers

extension View {
    /// Standard card chrome: surface background, large radius, soft shadow.
    func themeCard() -> some View {
        self
            .background(AppTheme.Colors.surface)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous))
            .shadow(color: AppTheme.Shadow.card.color,
                    radius: AppTheme.Shadow.card.radius,
                    x: AppTheme.Shadow.card.x,
                    y: AppTheme.Shadow.card.y)
    }

    /// Filled brand CTA — used on auth + onboarding screens.
    func primaryButton() -> some View {
        self
            .font(AppTheme.Fonts.headline())
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(AppTheme.Colors.brandGradient)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
            .shadow(color: AppTheme.Shadow.brand.color,
                    radius: AppTheme.Shadow.brand.radius,
                    x: 0, y: AppTheme.Shadow.brand.y)
    }

    /// Outlined secondary CTA — used as the "Back" button in onboarding.
    func secondaryButton() -> some View {
        self
            .font(AppTheme.Fonts.headline())
            .foregroundStyle(AppTheme.Colors.primary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(AppTheme.Colors.primary.opacity(0.10))
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
    }

    /// Chip / tag style for hashtags + interests.
    func chipStyle(isSelected: Bool = false) -> some View {
        self
            .font(AppTheme.Fonts.caption(.semibold))
            .padding(.horizontal, AppTheme.Spacing.sm)
            .padding(.vertical, AppTheme.Spacing.xxs + 2)
            .background(isSelected ? AppTheme.Colors.primary : AppTheme.Colors.surfaceSecondary)
            .foregroundStyle(isSelected ? Color.white : AppTheme.Colors.textSecondary)
            .clipShape(Capsule())
    }
}

// MARK: - HuskyMingleLogoView
//
// In-app brand mark — used on the splash screen, login screen, and anywhere
// else the brand needs to assert itself. Mirrors the AppIcon: husky-red disc,
// HM monogram in white, gold accent dot.

struct HuskyMingleLogoView: View {
    var size: CGFloat = 90
    var showWordmark: Bool = true

    var body: some View {
        VStack(spacing: size * 0.14) {
            ZStack {
                Circle()
                    .fill(AppTheme.Colors.brandGradient)
                    .frame(width: size, height: size)
                    .shadow(color: AppTheme.Colors.primary.opacity(0.45),
                            radius: size * 0.14, y: size * 0.06)

                Text("HM")
                    .font(.system(size: size * 0.42, weight: .black, design: .rounded))
                    .foregroundStyle(Color.white)
                    .tracking(-1)

                // Gold accent dot — bottom-right
                Circle()
                    .fill(AppTheme.Colors.gold)
                    .frame(width: size * 0.13, height: size * 0.13)
                    .offset(x: size * 0.28, y: size * 0.20)
                    .shadow(color: .black.opacity(0.15), radius: 2, y: 1)
            }

            if showWordmark {
                Text("HUSKYMINGLE")
                    .font(.system(size: size * 0.18, weight: .heavy, design: .rounded))
                    .foregroundStyle(AppTheme.Colors.primary)
                    .tracking(size * 0.02)
            }
        }
    }
}

#Preview {
    VStack(spacing: 40) {
        HuskyMingleLogoView(size: 120)
        HuskyMingleLogoView(size: 60, showWordmark: false)
    }
    .padding()
    .background(AppTheme.Colors.surfaceSecondary)
}
