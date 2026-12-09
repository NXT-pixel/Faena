---
description: Cross-cutting quality, accessibility, security, and performance standards for any web/frontend development (HTML, CSS, TypeScript, React, Next.js, Angular, Vue).
globs: **/*.html, **/*.css, **/*.scss, **/*.ts, **/*.tsx, **/*.js, **/*.jsx, **/*.vue
alwaysApply: false
---

# Web & Frontend Standards

Cross-cutting rule for any web code in `Proyecto/`. For framework-specific details, combine it with `rules/angular.md` + `rules/security/angular-security.md` (Angular) or `skills/frontend-patterns/SKILL.md` + `skills/frontend-a11y/SKILL.md` (React/Next.js).

## 1. Semantic HTML and Accessibility (A11y)

- **Native elements first:** use `<button type="button|submit">` for actions and `<a href>` for navigation. Do not use clickable `<div>` or `<span>` without `role`, `tabindex="0"`, and keyboard support (`Enter`/`Space`).
- **Hierarchy and landmarks:** a single `<main>` label, headings in order (`<h1>` → `<h2>` → `<h3>`, no skipped levels), and `<nav>`, `<header>`, `<footer>` when appropriate.
- **Accessible forms:** every `<input>`, `<select>`, and `<textarea>` must have `<label for="...">` (or `aria-label` if there is no visible label), error messages linked with `aria-describedby`, and `aria-invalid` state when validation fails.
- **Keyboard and focus:** every flow must be completable with the keyboard (`Tab`, `Shift+Tab`, `Escape` in modals/menus). Never remove `outline` without a visible replacement using `:focus-visible`.
- **Media:** descriptive `alt` on informative images and `alt=""` on decorative ones.

## 2. CSS, Design System, and UI States

- **Project tokens first:** use the CSS variables, theme utilities, or design system components defined in `rules/project/company-standards.md` or `tasks/context/tech-context.md`. Do not introduce arbitrary hex colors, typefaces, or spacing if a token exists.
- **No mixing UI libraries:** respect the repository's single component library; reuse shared components before creating new primitives.
- **All states required:** every async/interactive view or component must handle `loading` (skeleton/spinner), `empty`, `error` (with actionable message or retry), `disabled`, and `focus-visible`.
- **Modern, responsive layout:** prefer CSS Grid/Flexbox, relative units (`rem`, `%`, `dvh`), and mobile-first design. Avoid `!important`, magic `z-index`, and dynamic inline styles except for runtime-calculated values.

## 3. Client-Side Web Security

- **XSS prevention:** do not use `innerHTML`, `outerHTML`, `document.write`, `dangerouslySetInnerHTML`, or `bypassSecurityTrust*` with unsanitized data.
- **External links:** every link with `target="_blank"` must include `rel="noopener noreferrer"`.
- **Validation on both sides:** client validation improves UX; it never replaces server validation.
- **No secrets in the bundle:** no private API keys, secrets, or credentials in client code or public variables (`NEXT_PUBLIC_*`, `VITE_*`, production `environment.ts`).

## 4. Performance and Core Web Vitals

- **Avoid CLS (Layout Shift):** set `width`/`height` or `aspect-ratio` on images, embeds, and skeletons.
- **Lazy loading:** apply lazy loading to feature routes, heavy modals, and charts; optimize images with the framework's native mechanism (`NgOptimizedImage`, `next/image`, `loading="lazy"`).
- **Reactive hygiene and memory:** clean up subscriptions, `EventListener`, `IntersectionObserver`, and `setInterval`/`setTimeout` when destroying the component.
- **Efficient network:** avoid waterfall or duplicate cascading fetches; cancel or ignore stale responses in search/filter (`AbortController` or cancellable operators).

## 5. TypeScript, Contracts, and Quality

- **Strict typing:** no `any` or `@ts-ignore` in production code; use `unknown` + type narrowing or validation schemas (e.g. Zod) at external boundaries (API responses, query params, `localStorage`).
- **Separation of concerns:** keep components focused on presentation and interaction; extract business logic and HTTP calls to dedicated services/hooks/stores.
- **No debug noise:** do not leave `console.log`, `debugger`, or commented-out code in the final diff.