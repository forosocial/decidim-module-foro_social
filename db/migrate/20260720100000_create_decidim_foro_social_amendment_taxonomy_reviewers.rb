# frozen_string_literal: true
# db/migrate/20260720100000_create_decidim_foro_social_amendment_taxonomy_reviewers.rb
class CreateDecidimForoSocialAmendmentTaxonomyReviewers < ActiveRecord::Migration[7.0]
  def change
    create_table :decidim_forosocial_amendment_taxonomy_reviewers do |t|
      t.references :decidim_taxonomy, null: false, foreign_key: { to_table: :decidim_taxonomies }, index: false
      t.references :decidim_user, null: false, foreign_key: { to_table: :decidim_users }, index: false

      t.timestamps
    end

    add_index :decidim_forosocial_amendment_taxonomy_reviewers,
              [:decidim_taxonomy_id, :decidim_user_id],
              unique: true,
              name: 'idx_forosocial_taxonomy_reviewers_uniq'

    add_index :decidim_forosocial_amendment_taxonomy_reviewers,
              :decidim_user_id,
              name: 'idx_forosocial_taxonomy_reviewers_user'
  end
end
