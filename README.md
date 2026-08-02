# Decidim::ForoSocial

Customizaciones específicas de Foro Social para Decidim 0.31.4.

## Contenido actual

Sistema de coordinadores de revisión de enmiendas por taxonomía: permite
asignar, por taxonomía (p.ej. cada Pacto), un usuario coordinador que
sustituye al autor original de la propuesta como responsable de aceptar o
rechazar enmiendas sobre las propuestas taxonomizadas con ella -- tanto
propuestas oficiales (Pactos/Conflictos) como propuestas ciudadanas
(futuro componente "Propuestas"). El admin de instancia conserva acceso en
todo caso.

## Instalación en la app anfitriona

1. Añadir al `Gemfile`:

   ```ruby
   gem "decidim-foro_social", git: "git@github.com:forosocial/decidim-module-foro_social.git", branch: "main"
   ```

   ```bash
   bundle install
   ```

2. Copiar e instalar la migración (mecanismo estándar de Rails para
   engines aislados, autogenerado a partir de `isolate_namespace`):

   ```bash
   bundle exec rails decidim_foro_social:install:migrations
   bin/rails db:migrate
   ```

3. Reiniciar el servidor (y `bin/spring stop` si usas Spring).

   Las rutas de administración (`/admin/forosocial/amendment_taxonomy_reviewers`)
   se montan solas -- no hace falta tocar `config/routes.rb`.

4. Generar el guard de checksums MD5 para los dos archivos de decidim-core
   que este gem sobrescribe vía `prepend`:

   ```bash
   bin/rails generate decidim:foro_social:install
   ```

   Esto crea `spec/lib/overrides_reviewer_spec.rb` con los checksums MD5
   reales ya calculados contra tu instalación exacta de decidim-core --
   no hace falta correr `md5sum` a mano ni editar ningún array existente.

## Desinstalación

Quitar la gema del `Gemfile` y `bundle install` retira los dos `prepend`
de forma limpia e inmediata -- no queda rastro de código activo.

La tabla `decidim_forosocial_amendment_taxonomy_reviewers`, sin embargo,
**no se elimina sola**: es una migración ya aplicada y copiada a tu propio
`db/migrate/`, parte permanente del historial de tu base de datos igual
que cualquier otra migración tuya. Si quieres revertirla explícitamente:

```bash
bin/rails db:rollback:migration STEP=... # o una migración de bajada explícita
```

## Panel de administración

`/admin/forosocial/amendment_taxonomy_reviewers` -- restringido a
administradores de instancia.

## Tests

Este gem tiene su propia suite de specs, aislada de la app anfitriona, con
su propia dummy app de Decidim:

```bash
bundle exec rake  # genera la dummy app la primera vez, y corre los specs
```
