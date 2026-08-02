# frozen_string_literal: true

require "rails/generators"
require "digest"

module Decidim
  module ForoSocial
    module Generators
      # Uso: bin/rails generate decidim:foro_social:install
      #
      # Genera spec/lib/overrides_reviewer_spec.rb en la app anfitriona con
      # los checksums MD5 reales calculados en el momento de ejecutar el
      # generador, contra la instalación exacta de decidim-core presente en
      # el Gemfile.lock -- evita tener que correr `md5sum` a mano y pegar
      # el resultado en ningún array/hash existente.
      #
      # Vuelve a ejecutarlo cada vez que actualices decidim-core
      # deliberadamente y hayas confirmado que los overrides en
      # lib/decidim/foro_social/engine.rb siguen siendo correctos contra la
      # nueva versión -- así el guard vuelve a quedar en verde con los
      # checksums correctos para la nueva versión instalada.
      class InstallGenerator < Rails::Generators::Base
        desc "Genera el spec de checksums MD5 que vigila los overrides de decidim-foro_social sobre decidim-core."

        source_root File.expand_path("templates", __dir__)

        def copy_overrides_spec
          template "overrides_reviewer_spec.rb.erb", "spec/lib/overrides_reviewer_spec.rb"
        end

        def show_summary
          say ""
          say "spec/lib/overrides_reviewer_spec.rb generado con los checksums MD5 actuales.", :green
          say "Corre `bundle exec rspec spec/lib/overrides_reviewer_spec.rb` para confirmar que pasa."
        end

        private

        def decidim_core_path
          @decidim_core_path ||= begin
            spec = Gem.loaded_specs["decidim-core"]
            raise "No se encontró la gema decidim-core instalada -- ¿corriste `bundle install`?" unless spec

            spec.full_gem_path
          end
        end

        def permissions_file_path
          File.join(decidim_core_path, "app", "permissions", "decidim", "permissions.rb")
        end

        def amendments_helper_file_path
          File.join(decidim_core_path, "app", "helpers", "decidim", "amendments_helper.rb")
        end

        def permissions_md5
          Digest::MD5.file(permissions_file_path).hexdigest
        end

        def amendments_helper_md5
          Digest::MD5.file(amendments_helper_file_path).hexdigest
        end
      end
    end
  end
end
