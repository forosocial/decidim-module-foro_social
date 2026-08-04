# frozen_string_literal: true

module Decidim
  module ForoSocial
    # Se define explícitamente (aunque vacío) porque `isolate_namespace`
    # necesita que el módulo YA exista como constante en el momento de
    # llamarlo -- a diferencia del resto de este namespace, que aparece
    # implícitamente por el anidamiento en app/controllers/.../admin/...,
    # ese archivo todavía no se ha autocargado en este punto del arranque.
    module Admin
    end

    # Engine de administración: panel para asignar/quitar coordinadoras de
    # revisión de enmiendas por taxonomía. Se monta aparte del engine
    # principal (y aparte del admin engine de Decidim) porque las
    # taxonomías son de organización, no de un espacio participativo
    # concreto -- no hay un sitio "natural" ya existente en el admin de
    # Decidim donde encajar esto.
    #
    # Restringido a administradores de instancia: esta tabla concede un
    # permiso transversal (aceptar/rechazar enmiendas de cualquier
    # espacio), por lo que no se delega su gestión a roles de espacio.
    #
    # Se automonta -- ver el initializer "decidim_foro_social_admin.mount_routes"
    # más abajo, no hace falta tocar el routes.rb de la app anfitriona.
    class AdminEngine < ::Rails::Engine
      isolate_namespace Decidim::ForoSocial::Admin

      paths["db/migrate"] = nil

      routes do
        resources :amendment_taxonomy_reviewers, only: [:index, :new, :create, :destroy]
        root to: "amendment_taxonomy_reviewers#index"
      end

      # Auto-montaje: evita que la app anfitriona tenga que editar su propio
      # config/routes.rb a mano. Rails::Engine no monta engines aislados por
      # el simple hecho de estar en el Gemfile -- hay que decirle
      # explícitamente dónde, y lo hacemos aquí en vez de pedírselo a quien
      # instale el gem.
      initializer "decidim_foro_social_admin.mount_routes" do
        Rails.application.routes.append do
          mount Decidim::ForoSocial::AdminEngine => "/admin/forosocial"
        end
      end

      initializer "decidim_foro_social_admin.admin_menu" do
        Decidim.menu :admin_menu do |menu|
          menu.add_item :forosocial_amendment_taxonomy_reviewers,
                         I18n.t("menu.amendment_taxonomy_reviewers", scope: "decidim.foro_social.admin", default: "Coordinadoras de enmiendas"),
                         Decidim::ForoSocial::AdminEngine.routes.url_helpers.root_path,
                         icon_name: "shield-check-line",
                         position: 8.7,
                         active: :inclusive
        end
      end

      def load_seed
        # No hay datos semilla propios: las asignaciones de coordinadora se
        # gestionan a mano desde el panel de administración.
      end
    end
  end
end
