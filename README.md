# Decidim::ForoSocial

Customizaciones específicas de Foro Social para Decidim 0.31.4.

## Contenido actual

Sistema de coordinadoras de revisión de enmiendas o propuestas por taxonomía: permite asignar, por taxonomía (p.e. cada Pacto), una usuaria coordinadora que
sustituye al autor original de la propuesta como responsable de aceptar o rechazar enmiendas sobre las propuestas del Pacto que coordina. Tiene validez tanto en 
propuestas oficiales (Pactos/Conflictos) como propuestas ciudadanas("Propuestas") sustituyendo a la creadora de la misma para estas dos tareas. Sin embargo, las administradoras de la instancia conservan todos los permisos.

Si no está definida una coordinadora para una determinada taxonomía, el comportamiento es el originalmente definido por Decidim: sólo los creadores de la propuesta pueden aprobar o rechazar las enmiendas y propuestas.

El controlador $(bundle show decidim-foro_social)/app/controllers/decidim/foro_social/admin/amendment_taxonomy_reviewers_controller.rb incluye un filtrado por parent_id del conjunto de taxonomías definido en el array `parent_taxonomies`: para el Foro Social ** sólo pueden seleccionarse Pactos**, sin embargo modificando el array puede particularizarse.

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

4. Generar el guardian de checksums MD5 para los dos archivos de decidim-core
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

Restringido a las administradoras de instancia, disponemos de un nuevo botón de acción en la barra vertical:
<p align="left">
  <img src="images/boton_barra_lateral.png" alt="Botón en barra vertical" width="80">
</p>

Al pulsarlo accedemos al panel de cooordinadoras:
<p align="left">
  <img src="images/index.png" alt="Panel de coordinadoras" width="800">
</p>

Pulsando en el botón "Asignar coordinadora" accedemos al formulario para añadir coordinadora para cada Pacto:
<p align="left">
  <img src="images/new.png" alt="Formulario" width="800">
</p>

## Tests

Esta gem tiene su propia suite de specs, aislada de la app anfitriona, con
su propia dummy app de Decidim:

```bash
bin/rails db:environment:set RAILS_ENV=test
bundle exec rake  # genera la dummy app la primera vez, y corre los specs
```
