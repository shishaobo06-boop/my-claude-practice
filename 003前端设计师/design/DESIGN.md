---
name: Fulfillment Command
colors:
  surface: '#f8f9ff'
  surface-dim: '#cbdbf5'
  surface-bright: '#f8f9ff'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#eff4ff'
  surface-container: '#e5eeff'
  surface-container-high: '#dce9ff'
  surface-container-highest: '#d3e4fe'
  on-surface: '#0b1c30'
  on-surface-variant: '#444653'
  inverse-surface: '#213145'
  inverse-on-surface: '#eaf1ff'
  outline: '#757684'
  outline-variant: '#c4c5d5'
  surface-tint: '#3755c3'
  primary: '#00288e'
  on-primary: '#ffffff'
  primary-container: '#1e40af'
  on-primary-container: '#a8b8ff'
  inverse-primary: '#b8c4ff'
  secondary: '#0051d5'
  on-secondary: '#ffffff'
  secondary-container: '#316bf3'
  on-secondary-container: '#fefcff'
  tertiary: '#611e00'
  on-tertiary: '#ffffff'
  tertiary-container: '#872d00'
  on-tertiary-container: '#ffa583'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#dde1ff'
  primary-fixed-dim: '#b8c4ff'
  on-primary-fixed: '#001453'
  on-primary-fixed-variant: '#173bab'
  secondary-fixed: '#dbe1ff'
  secondary-fixed-dim: '#b4c5ff'
  on-secondary-fixed: '#00174b'
  on-secondary-fixed-variant: '#003ea8'
  tertiary-fixed: '#ffdbce'
  tertiary-fixed-dim: '#ffb59a'
  on-tertiary-fixed: '#380d00'
  on-tertiary-fixed-variant: '#802a00'
  background: '#f8f9ff'
  on-background: '#0b1c30'
  surface-variant: '#d3e4fe'
typography:
  metric-xl:
    fontFamily: Inter
    fontSize: 28px
    fontWeight: '700'
    lineHeight: 34px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Inter
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
    letterSpacing: -0.015em
  headline-md:
    fontFamily: Inter
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 24px
    letterSpacing: -0.01em
  headline-sm:
    fontFamily: Inter
    fontSize: 15px
    fontWeight: '600'
    lineHeight: 20px
  body-lg:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  body-md:
    fontFamily: Inter
    fontSize: 13px
    fontWeight: '400'
    lineHeight: 18px
  body-sm:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '400'
    lineHeight: 16px
  label-lg:
    fontFamily: Inter
    fontSize: 13px
    fontWeight: '500'
    lineHeight: 18px
  label-md:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '500'
    lineHeight: 16px
  label-sm:
    fontFamily: Inter
    fontSize: 11px
    fontWeight: '600'
    lineHeight: 14px
    letterSpacing: 0.02em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  gutter: 1rem
  margin: 1.5rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2rem
---

## Brand & Style

This design system is built for enterprise supply chain and order fulfillment operations teams, including logistics coordinators, procurement managers, and operations directors. The interface must evoke clarity, operational control, and immediate situational awareness under high-volume data loads.

The visual language follows a **Corporate / Modern** aesthetic tailored for high-density data environments. It pairs a restrained light-mode canvas with crisp, structured containers and a disciplined semantic color system. Rather than decorative flourishes, the design system relies on strict grid alignment, tabular numeric precision, and unmistakable risk signaling so operators can scan thousands of SKUs, shipments, and fulfillment milestones without visual fatigue.

## Colors

The palette is anchored in a cool, neutral light mode that maximizes legibility for dense tables and charts while reserving saturated hues strictly for interactive focus and supply chain risk states.

- **Surfaces & Borders**: Use `#F5F7FA` for the global page background and `#FFFFFF` for elevated card containers. Separate containers and table rows with crisp `1px` borders in `#E2E8F0`.
- **Brand & Interactive**: Deep navy (`#1E40AF`) serves as the primary brand anchor for active navigation, primary headings, and key structural accents. Cobalt blue (`#2563EB`) is reserved for primary action buttons, active links, and focus rings.
- **Semantic Risk Palette**:
  - **Overdue**: `#DC2626` foreground on `#FEF2F2` tinted surface.
  - **Arrival-Overdue**: `#EA580C` foreground on `#FFF7ED` tinted surface.
  - **Warning / At-Risk**: `#D97706` foreground on `#FFFBEB` tinted surface.
  - **On-Time / Healthy**: `#16A34A` foreground on `#F0FDF4` tinted surface.
  - **Normal / Neutral**: `#64748B` foreground on `#F8FAFC` tinted surface.

## Typography

Typography is engineered for bilingual enterprise legibility and rapid numeric scanning. The font stack prioritizes `PingFang SC`, `Microsoft YaHei`, and `Inter` (`font-family: "Inter", "PingFang SC", "Microsoft YaHei", sans-serif`).

- **Tabular Numerals**: Apply `font-variant-numeric: tabular-nums` globally to all KPI metrics, table cells, order IDs, dates, timestamps, quantities, and currency values so columns align vertically.
- **Hierarchy**: `metric-xl` is reserved for top-level KPI summary cards. `headline-lg` and `headline-md` structure page headers and card titles, while `body-md` (13px) and `label-md` (12px) carry the bulk of dense data tables and filter controls.

## Layout & Spacing

The layout uses a **12-column fluid grid** designed to maximize viewport real estate on wide enterprise monitors while maintaining clean breathing room between data modules.

- **Desktop (>= 1280px)**: 12 columns with `1rem` (16px) gutters and `1.5rem` (24px) outer page margins. KPI summary rows typically span 3 columns per card (4-up) or 2 columns (6-up); primary analytical charts and order tables span 6, 8, or 12 columns.
- **Tablet (768px - 1279px)**: Reflows to an 8-column fluid grid with `1rem` gutters and `1rem` margins. Side-by-side 6-column charts stack vertically.
- **Mobile (< 768px)**: Collapses to a 4-column grid with `0.75rem` gutters and `1rem` margins. Data tables enable horizontal scrolling with a pinned first column (Order ID / SKU).
- **Component Rhythm**: Use `space-md` (16px) for standard card padding, `space-sm` (8px) for tight inline element gaps (icon-to-label, badge groups), and `space-xs` (4px) for compact table cell padding.

## Elevation & Depth

Visual hierarchy relies on **low-contrast outlines** and tonal surface separation rather than heavy drop shadows.

- **Base Canvas vs. Cards**: The `#F5F7FA` page background recedes behind crisp `#FFFFFF` cards bounded by `1px solid #E2E8F0` borders. This flat, high-clarity treatment prevents visual noise when dozens of widgets and table rows appear on screen simultaneously.
- **Interactive & Floating Layers**: Dropdown menus, date-range pickers, tooltips, and modal dialogs use a subtle ambient shadow (`0 4px 12px rgba(15, 23, 42, 0.08)`) paired with a `1px solid #E2E8F0` border to establish clear z-axis separation over dense tables.

## Shapes

The design system uses a **Rounded (`8px` / `0.5rem`)** shape language for all primary containers, cards, and modals. This softens the rigidity of dense enterprise grids while preserving a sharp, technical edge.

- **Cards & Containers**: `8px` (`0.5rem`) border radius.
- **Inputs, Buttons & Table Toolbars**: `6px` (`0.375rem`) border radius for compact alignment within card headers.
- **Status Chips & Risk Badges**: `4px` (`0.25rem`) for compact inline table tags, or full pill (`9999px`) for standalone filter counters.

## Components

- **Buttons**: Primary actions use `#2563EB` fill with `#FFFFFF` text (`6px` radius, `32px` height for compact toolbars, `36px` for forms). Secondary buttons use `#FFFFFF` fill with `1px solid #E2E8F0` border and `#1E293B` text.
- **Status Chips**: Semantic risk badges pair `1px` subtle borders or tinted backgrounds with high-contrast text (`#FEF2F2`/`#DC2626` for Overdue, `#FFF7ED`/`#EA580C` for Arrival-Overdue, `#FFFBEB`/`#D97706` for Warning, `#F0FDF4`/`#16A34A` for On-Time, `#F8FAFC`/`#64748B` for Normal).
- **Data Tables & Lists**: High-density rows (`40px` height) with `1px solid #E2E8F0` bottom dividers, `#F8FAFC` sticky headers, and `#F1F5F9` row hover states. All numeric columns right-align with `tabular-nums`.
- **Checkboxes & Radio Buttons**: `16px` controls with `1px solid #CBD5E1` borders, transitioning to `#2563EB` fill when checked.
- **Input Fields**: `32px` or `36px` height, `#FFFFFF` background, `1px solid #E2E8F0` border, and `#2563EB` focus ring (`0 0 0 2px rgba(37, 99, 235, 0.15)`).
- **Cards**: `#FFFFFF` surface, `1px solid #E2E8F0` border, `8px` radius, and `16px` (`space-md`) internal padding. KPI cards pair a `label-md` title, `metric-xl` value, and a compact semantic trend badge.
- **Shipment Milestone Stepper**: Horizontal node-and-line progress indicator using `#16A34A` for completed legs, `#2563EB` for active transit, and `#DC2626` / `#EA580C` for delayed checkpoints.