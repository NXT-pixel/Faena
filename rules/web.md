---
description: Estándares transversales de calidad, accesibilidad, seguridad y rendimiento para cualquier desarrollo web/frontend (HTML, CSS, TypeScript, React, Next.js, Angular, Vue).
globs: **/*.html, **/*.css, **/*.scss, **/*.ts, **/*.tsx, **/*.js, **/*.jsx, **/*.vue
alwaysApply: false
---

# Web & Frontend Standards

Regla transversal para cualquier código web en `Proyecto/`. Para detalles específicos de framework, combínala con `rules/angular.md` + `rules/security/angular-security.md` (Angular) o `skills/frontend-patterns/SKILL.md` + `skills/frontend-a11y/SKILL.md` (React/Next.js).

## 1. HTML Semántico y Accesibilidad (A11y)

- **Elementos nativos primero:** usa `<button type="button|submit">` para acciones y `<a href>` para navegación. Prohibido usar `<div>` o `<span>` clickables sin `role`, `tabindex="0"` y soporte de teclado (`Enter`/`Space`).
- **Jerarquía y landmarks:** una única etiqueta `<main>`, encabezados en orden (`<h1>` → `<h2>` → `<h3>`, sin saltar niveles) y `<nav>`, `<header>`, `<footer>` cuando corresponda.
- **Formularios accesibles:** todo `<input>`, `<select>` y `<textarea>` debe tener `<label for="...">` (o `aria-label` si no hay etiqueta visible), mensajes de error vinculados con `aria-describedby` y estado `aria-invalid` cuando falle la validación.
- **Teclado y foco:** todo flujo debe completarse con teclado (`Tab`, `Shift+Tab`, `Escape` en modales/menús). Nunca elimines `outline` sin un reemplazo visible con `:focus-visible`.
- **Medios:** `alt` descriptivo en imágenes informativas y `alt=""` en decorativas.

## 2. CSS, Design System y Estados de UI

- **Tokens del proyecto primero:** usa las variables CSS, utilidades del tema o componentes del sistema de diseño definido en `rules/project/company-standards.md` o `tasks/context/tech-context.md`. No introduzcas colores hex, tipografías ni espaciados arbitrarios si existe un token.
- **Sin mezclar librerías UI:** respeta la librería única de componentes del repositorio; reutiliza componentes compartidos antes de crear primitives nuevas.
- **Todos los estados obligatorios:** toda vista o componente asíncrono/interactivo debe contemplar `loading` (skeleton/spinner), `empty`, `error` (con mensaje accionable o retry), `disabled` y `focus-visible`.
- **Layout moderno y responsivo:** prioriza CSS Grid/Flexbox, unidades relativas (`rem`, `%`, `dvh`) y diseño mobile-first. Evita `!important`, `z-index` mágicos y estilos inline dinámicos salvo valores calculados en runtime.

## 3. Seguridad Web en Cliente

- **Prevención de XSS:** prohibido usar `innerHTML`, `outerHTML`, `document.write`, `dangerouslySetInnerHTML` o `bypassSecurityTrust*` con datos no sanitizados.
- **Links externos:** todo enlace con `target="_blank"` debe incluir `rel="noopener noreferrer"`.
- **Validación en ambos lados:** la validación en cliente mejora UX, nunca reemplaza la validación en servidor.
- **Sin secretos en el bundle:** ninguna API key privada, secreto o credencial en código cliente o variables públicas (`NEXT_PUBLIC_*`, `VITE_*`, `environment.ts` de producción).

## 4. Rendimiento y Core Web Vitals

- **Evita CLS (Layout Shift):** define `width`/`height` o `aspect-ratio` en imágenes, embeds y skeletons.
- **Carga diferida:** aplica lazy loading a rutas de features, modales pesados y gráficos; optimiza imágenes con el mecanismo nativo del framework (`NgOptimizedImage`, `next/image`, `loading="lazy"`).
- **Higiene reactiva y memoria:** limpia suscripciones, `EventListener`, `IntersectionObserver` y `setInterval`/`setTimeout` al destruir el componente.
- **Red eficiente:** evita waterfalls o fetches duplicados en cascada; cancela o ignora respuestas obsoletas en búsquedas/filtros (`AbortController` o operadores cancelables).

## 5. TypeScript, Contratos y Calidad

- **Tipado estricto:** prohibido `any` o `@ts-ignore` en código de producción; usa `unknown` + type narrowing o schemas de validación (ej. Zod) en bordes externos (respuestas API, query params, `localStorage`).
- **Separación de responsabilidades:** mantén los componentes enfocados en presentación e interacción; extrae lógica de negocio y llamadas HTTP a servicios/hooks/stores dedicados.
- **Sin ruido de depuración:** prohibido dejar `console.log`, `debugger` o código comentado en el diff final.
