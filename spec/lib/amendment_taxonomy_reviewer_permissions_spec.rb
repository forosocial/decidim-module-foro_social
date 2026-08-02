# frozen_string_literal: true

require "spec_helper"

describe "Decidim::Permissions#amend_action? (Decidim::ForoSocial)" do
  subject { described_class.new(user, permission_action, context).permissions }

  let(:described_class) { Decidim::Permissions }
  let(:organization) { create(:organization) }
  let(:taxonomy) { create(:taxonomy, :with_parent, organization:) }
  let(:component) do
    create(:proposal_component, participatory_space: create(:participatory_process, organization:))
  end
  let(:proposal_author) { create(:user, organization:) }
  let(:coordinator) { create(:user, organization:) }
  let(:other_user) { create(:user, organization:) }
  let(:instance_admin) { create(:user, organization:, admin: true) }

  let(:permission_action) { Decidim::PermissionAction.new(scope: :public, action: action, subject: :amendment) }
  let(:action) { :accept }
  let(:context) do
    {
      current_component: component,
      current_settings: component.current_settings,
      amendable: amendable
    }
  end

  before do
    component.update!(settings: { amendments_enabled: true })
    component.update!(default_step_settings: { amendment_reaction_enabled: true })
  end

  context "cuando la propuesta es oficial" do
    let(:amendable) do
      create(:proposal, :official, component:).tap do |p|
        p.taxonomies << taxonomy
      end
    end

    context "y hay coordinador configurado para la taxonomía" do
      before { Decidim::ForoSocial::AmendmentTaxonomyReviewer.create!(taxonomy:, user: coordinator) }

      it "permite al coordinador" do
        expect(described_class.new(coordinator, permission_action, context).permissions).to be_allowed
      end

      it "permite al admin de instancia (válvula de escape)" do
        expect(described_class.new(instance_admin, permission_action, context).permissions).to be_allowed
      end

      it "NO permite a un tercero sin relación" do
        expect(described_class.new(other_user, permission_action, context).permissions).not_to be_allowed
      end
    end

    context "y NO hay coordinador configurado para la taxonomía (fallback nativo)" do
      it "solo permite al admin de instancia" do
        expect(described_class.new(instance_admin, permission_action, context).permissions).to be_allowed
        expect(described_class.new(other_user, permission_action, context).permissions).not_to be_allowed
      end
    end
  end

  context "cuando la propuesta NO es oficial" do
    let(:amendable) do
      create(:proposal, component:, users: [proposal_author]).tap do |p|
        p.taxonomies << taxonomy
      end
    end

    context "y hay coordinador configurado para la taxonomía" do
      before { Decidim::ForoSocial::AmendmentTaxonomyReviewer.create!(taxonomy:, user: coordinator) }

      it "el autor original YA NO puede aceptar/rechazar" do
        expect(described_class.new(proposal_author, permission_action, context).permissions).not_to be_allowed
      end

      it "el coordinador sí puede" do
        expect(described_class.new(coordinator, permission_action, context).permissions).to be_allowed
      end

      it "el admin de instancia también puede" do
        expect(described_class.new(instance_admin, permission_action, context).permissions).to be_allowed
      end
    end

    context "y NO hay coordinador configurado para la taxonomía (fallback nativo)" do
      it "el autor original conserva el permiso" do
        expect(described_class.new(proposal_author, permission_action, context).permissions).to be_allowed
      end

      it "un tercero sin relación no puede" do
        expect(described_class.new(other_user, permission_action, context).permissions).not_to be_allowed
      end
    end
  end
end
