# frozen_string_literal: true

module Decidim
  module ForoSocial
    # Relación muchos-a-muchos: qué usuario puede aceptar/rechazar enmiendas
    # de propuestas taxonomizadas bajo una taxonomía concreta (p.ej. un
    # Pacto), con independencia del componente (Conflictos, Propuestas,
    # etc.) en el que viva la propuesta. Cuando hay una fila para una
    # taxonomía, ese/esos usuario(s) sustituyen al autor original como
    # responsables de revisar enmiendas sobre las propuestas taxonomizadas
    # con ella (ver Decidim::ForoSocial::Engine para la lógica completa).
    class AmendmentTaxonomyReviewer < ApplicationRecord
      self.table_name = "decidim_forosocial_amendment_taxonomy_reviewers"

      # No se usa inverse_of para no requerir un has_many recíproco en
      # Decidim::Taxonomy / Decidim::User (evitaríamos así otro override
      # sobre modelos core solo para declarar la asociación inversa).
      belongs_to :taxonomy,
                 class_name: "Decidim::Taxonomy",
                 foreign_key: "decidim_taxonomy_id"

      belongs_to :user,
                 class_name: "Decidim::User",
                 foreign_key: "decidim_user_id"

      validates :taxonomy, :user, presence: true
      validates :user, uniqueness: { scope: :decidim_taxonomy_id }

      validate :user_belongs_to_taxonomy_organization

      private

      def user_belongs_to_taxonomy_organization
        return if taxonomy.blank? || user.blank?
        return if user.organization == taxonomy.organization

        errors.add(:user, :invalid)
      end
    end
  end
end
