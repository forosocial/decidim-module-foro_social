# frozen_string_literal: true

require "spec_helper"

module Decidim
  module ForoSocial
    describe AmendmentTaxonomyReviewer do
      let(:organization) { create(:organization) }
      let(:taxonomy) { create(:taxonomy, :with_parent, organization:) }
      let(:user) { create(:user, organization:) }

      subject { described_class.new(taxonomy:, user:) }

      it "es válido con datos correctos" do
        expect(subject).to be_valid
      end

      it "no permite asignar el mismo usuario dos veces a la misma taxonomía" do
        described_class.create!(taxonomy:, user:)
        duplicate = described_class.new(taxonomy:, user:)

        expect(duplicate).not_to be_valid
      end

      it "no permite asignar un usuario de otra organización" do
        other_org_user = create(:user, organization: create(:organization))
        subject.user = other_org_user

        expect(subject).not_to be_valid
      end
    end
  end
end
