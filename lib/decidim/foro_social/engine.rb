# frozen_string_literal: true

require "rails"
require "decidim/core"

module Decidim
  module ForoSocial
    # Engine principal del módulo. No expone rutas públicas propias -- solo
    # aplica los overrides sobre decidim-core y hace disponibles el modelo
    # Decidim::ForoSocial::AmendmentTaxonomyReviewer (autoload estándar de
    # Rails sobre app/models) para el resto de la aplicación.
    #
    # Los overrides en sí (ver AmendmentTaxonomyReviewerPermissions y
    # AmendmentTaxonomyReviewerHelperPermissions más abajo) sustituyen
    # métodos completos de decidim-core, no los extienden por composición
    # (`super`). Cualquier actualización de decidim-core requiere revisar
    # ambos antes de actualizar la gem -- el guard de checksums MD5 en
    # spec/lib/overrides_spec.rb de la app anfitriona es la señal de alarma.
    class Engine < ::Rails::Engine
      isolate_namespace Decidim::ForoSocial

      # -----------------------------------------------------------------
      # Override 1: Decidim::Permissions#amend_action?
      # Archivo vigilado en la app anfitriona: app/permissions/decidim/permissions.rb
      # Protege el endpoint real (:accept / :reject sobre :amendment).
      # -----------------------------------------------------------------
      module AmendmentTaxonomyReviewerPermissions
        private

        def amend_action?
          return unless permission_action.subject == :amendment
          return disallow! unless component.settings.amendments_enabled

          case permission_action.action
          when :create
            return allow! if component.current_settings.amendment_creation_enabled
          when :accept, :reject
            return disallow! unless component.current_settings.amendment_reaction_enabled

            amendable = context.fetch(:amendable, nil)

            # Si hay coordinador(es) configurado(s) para alguna taxonomía
            # del amendable, ELLOS deciden -- sustituyen al autor y a la
            # rama `official?` nativa, no se suman. Por eso este bloque
            # hace `return` en todas sus ramas y va antes de la lógica
            # nativa.
            if taxonomy_reviewers_configured?(amendable)
              return allow! if taxonomy_amendment_reviewer?(amendable)
              return allow! if user.admin?

              return disallow!
            end

            if amendable.respond_to?(:official?) && amendable.official?
              return allow! if user.admin?

              return disallow!
            end

            return disallow! unless amendable.authored_by?(user)

            return allow!
          when :promote
            return allow! if component.current_settings.amendment_promotion_enabled
          end

          amendment = context.fetch(:amendment, nil)
          toggle_allow(amendment&.amender == user)
        end

        def taxonomy_reviewers_configured?(amendable)
          taxonomy_reviewers_relation(amendable)&.exists? || false
        end

        def taxonomy_amendment_reviewer?(amendable)
          taxonomy_reviewers_relation(amendable)&.exists?(decidim_user_id: user.id) || false
        end

        def taxonomy_reviewers_relation(amendable)
          return nil unless amendable&.respond_to?(:taxonomies)

          taxonomy_ids = amendable.taxonomies.pluck(:id)
          return nil if taxonomy_ids.empty?

          Decidim::ForoSocial::AmendmentTaxonomyReviewer.where(decidim_taxonomy_id: taxonomy_ids)
        end
      end

      # -----------------------------------------------------------------
      # Override 2: Decidim::AmendmentsHelper#allowed_to_accept_and_reject?
      # Archivo vigilado en la app anfitriona: app/helpers/decidim/amendments_helper.rb
      # Decide si la VISTA pinta los botones Aceptar/Rechazar. NO consulta
      # el sistema de permisos de Decidim -- reimplementa la misma lógica
      # nativa de forma independiente, por eso hace falta este segundo
      # override además del de permissions.rb (descubierto porque, sin él,
      # el coordinador tenía el permiso real pero no veía los botones).
      # -----------------------------------------------------------------
      module AmendmentTaxonomyReviewerHelperPermissions
        def allowed_to_accept_and_reject?(emendation)
          return unless emendation.amendment.evaluating?

          amendable = emendation.amendable

          if taxonomy_reviewers_configured?(amendable)
            return taxonomy_amendment_reviewer?(amendable) || current_user.admin?
          end

          return current_user.admin? if amendable.respond_to?(:official?) && amendable.official?

          amendable.created_by?(current_user)
        end

        private

        def taxonomy_reviewers_configured?(amendable)
          taxonomy_reviewers_relation(amendable)&.exists? || false
        end

        def taxonomy_amendment_reviewer?(amendable)
          taxonomy_reviewers_relation(amendable)&.exists?(decidim_user_id: current_user.id) || false
        end

        def taxonomy_reviewers_relation(amendable)
          return nil unless amendable&.respond_to?(:taxonomies)

          taxonomy_ids = amendable.taxonomies.pluck(:id)
          return nil if taxonomy_ids.empty?

          Decidim::ForoSocial::AmendmentTaxonomyReviewer.where(decidim_taxonomy_id: taxonomy_ids)
        end
      end

      initializer "decidim_foro_social.taxonomy_reviewer_overrides" do
        Rails.application.config.to_prepare do
          Decidim::Permissions.prepend(Decidim::ForoSocial::Engine::AmendmentTaxonomyReviewerPermissions)
          Decidim::AmendmentsHelper.prepend(Decidim::ForoSocial::Engine::AmendmentTaxonomyReviewerHelperPermissions)
        end
      end
    end
  end
end
