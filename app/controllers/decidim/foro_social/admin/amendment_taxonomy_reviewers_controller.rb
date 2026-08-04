# frozen_string_literal: true

module Decidim
  module ForoSocial
    module Admin
      # conrolador para definir revisores, taxonomias y usuarios
      class AmendmentTaxonomyReviewersController < Decidim::Admin::ApplicationController
        layout 'decidim/admin/users'

        before_action :ensure_instance_admin!

        def index
          @reviewers = Decidim::ForoSocial::AmendmentTaxonomyReviewer
                       .joins(:taxonomy, :user)
                       .where(decidim_taxonomies: { decidim_organization_id: current_organization.id })
                       .order('decidim_taxonomies.id, decidim_users.name')
        end

        def new

          @reviewer = Decidim::ForoSocial::AmendmentTaxonomyReviewer.new

          # IMPORTANTE
          # sólo serán elegibles las taxonomías de pactos, cuyo parent_id es 2 o 3
          # caso que en un futuro quedamos añadir otras, podemos ampliarlo o modificar
          # la siguiente variable
          parent_taxonomies = [2, 3]

          @taxonomies = current_organization.taxonomies
          @taxonomies = @taxonomies.where(parent_id: parent_taxonomies)
          @taxonomies = @taxonomies.sort_by do |t|
            translated_attribute(t.name).to_s.downcase
          end

          @users = current_organization.users.where(admin: false)
          @users = @users.sort_by { |u| u.name.to_s.downcase }
        end

        def create
          @reviewer = Decidim::ForoSocial::AmendmentTaxonomyReviewer.new(reviewer_params)

          if @reviewer.save
            flash[:notice] = t('.success', default: 'Coordinadora asignada correctamente')
            redirect_to amendment_taxonomy_reviewers_path
          else
            flash.now[:alert] = t('.error', default: 'No se pudo asignar la coordinadora')
            @taxonomies = current_organization.taxonomies
            @users = current_organization.users.where(admin: false)
            render :new
          end
        end

        def destroy
          reviewer = Decidim::ForoSocial::AmendmentTaxonomyReviewer
                     .joins(:taxonomy)
                     .where(decidim_taxonomies: { decidim_organization_id: current_organization.id })
                     .find(params[:id])
          reviewer.destroy!

          flash[:notice] = t('.success', default: 'Coordinadora eliminada correctamente')
          redirect_to amendment_taxonomy_reviewers_path
        end

        private

        def ensure_instance_admin!
          return if current_user&.admin?

          flash[:alert] = t('decidim.admin.exceptions.action_unauthorized', default: 'No autorizado')
          redirect_to main_app.decidim_admin.root_path
        end

        def reviewer_params
          params.require(:amendment_taxonomy_reviewer).permit(:decidim_taxonomy_id, :decidim_user_id)
        end
      end
    end
  end
end
