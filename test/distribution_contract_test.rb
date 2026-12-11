require "json"
require "minitest/autorun"
require "yaml"

class DistributionContractTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)
  PACKAGE_VERSION = "1.1.1".freeze
  MCP_ENDPOINT = "https://mcp.pipecorn.com/mcp".freeze

  EXPECTED_SKILLS = %w[
    pipecorn-abm
    pipecorn-account-list
    pipecorn-account-research
    pipecorn-alerts
    pipecorn-budget
    pipecorn-call-list
    pipecorn-champion-tracking
    pipecorn-competitor-conquest
    pipecorn-crm
    pipecorn-csv
    pipecorn-daily-leads
    pipecorn-data-hygiene
    pipecorn-france-smb
    pipecorn-growth-signals
    pipecorn-hiring-signals
    pipecorn-icp
    pipecorn-inbound
    pipecorn-lookalike
    pipecorn-meeting
    pipecorn-new-hires
    pipecorn-onboarding
    pipecorn-org
    pipecorn-outreach
    pipecorn-prospecting
    pipecorn-qualify
    pipecorn-sales-navigator
    pipecorn-sequence
    pipecorn-social-selling
    pipecorn-talent
    pipecorn-tam
    pipecorn-tech-stack
    pipecorn-territories
    pipecorn-warm-intros
    pipecorn-winback
  ].freeze

  MCP_TOOLS = %w[
    advanced_search_leads bulk_enrich_contacts create_alert create_company_signal_alert
    create_job_posting_alert create_list create_persona create_social_listening_alert
    create_stack_alert delete_alert delete_persona delete_search enrich_account enrich_lead
    extract_comments extract_competitor_followers extract_post_engagers extract_posts
    extract_reactions find_account_warm_intros find_companies_hiring find_connections
    find_growing_companies find_lead_lookalikes find_lookalike_companies find_new_hires
    find_warm_intros get_account_status get_alert get_bulk_enrichment get_company_hiring
    get_company_stack get_contact_enrichment get_credits get_email_verification get_headcount
    get_integration_campaigns get_job_result get_list get_lists get_persona get_search
    get_searches list_alerts list_integrations list_personas preview_advanced_search_leads
    preview_competitor_followers preview_lead_lookalikes preview_search_accounts
    preview_search_accounts_by_stack push_to_integration report_wrong_email report_wrong_phone
    reverse_email_lookup reverse_phone_lookup search_accounts search_accounts_by_stack
    search_industries search_leads search_leads_in_company search_locations search_technologies
    single_enrich_contact track_job_changes update_lead_status update_list update_persona
    verify_email
  ].freeze

  AGENT_SKILLS_FRONTMATTER_KEYS = %w[allowed-tools compatibility description license metadata name].freeze
  JSON_MANIFESTS = %w[
    plugin.json
    mcp.json
    .mcp.json
    gemini-extension.json
    .claude-plugin/plugin.json
    .claude-plugin/marketplace.json
  ].freeze
  VERSIONED_MANIFESTS = %w[plugin.json gemini-extension.json .claude-plugin/plugin.json].freeze
  SPENDING_TOOLS = %w[
    advanced_search_leads search_accounts search_accounts_by_stack bulk_enrich_contacts
    find_companies_hiring extract_competitor_followers find_lead_lookalikes
  ].freeze

  def test_exactly_the_expected_skills_exist
    assert_equal EXPECTED_SKILLS.sort, skill_names
  end

  def test_the_mcp_server_exposes_sixty_nine_tools
    assert_equal 69, MCP_TOOLS.uniq.size
  end

  def test_frontmatter_uses_only_agent_skills_standard_keys
    offenders = EXPECTED_SKILLS.to_h { |name| [name, frontmatter(name).keys - AGENT_SKILLS_FRONTMATTER_KEYS] }
                               .reject { |_, keys| keys.empty? }

    assert_empty offenders
  end

  def test_frontmatter_name_matches_the_folder
    mismatches = EXPECTED_SKILLS.reject { |name| frontmatter(name)["name"] == name }

    assert_empty mismatches
  end

  def test_descriptions_fit_the_agent_skills_limit
    too_long = EXPECTED_SKILLS.select { |name| frontmatter(name).fetch("description").length > 1024 }

    assert_empty too_long
  end

  def test_skills_link_their_reference_copy
    missing = EXPECTED_SKILLS.reject { |name| skill_body(name).include?("(references/pipecorn-reference.md)") }

    assert_empty missing
  end

  def test_skills_only_reference_tools_the_server_exposes
    unknown = EXPECTED_SKILLS.flat_map { |name| referenced_tools(skill_body(name)) }.uniq - MCP_TOOLS

    assert_empty unknown, "Unknown tools referenced: #{unknown.inspect}"
  end

  def test_shared_reference_only_names_tools_the_server_exposes
    unknown = referenced_tools(shared_reference) - MCP_TOOLS

    assert_empty unknown, "Unknown tools in shared reference: #{unknown.inspect}"
  end

  def test_shared_reference_mentions_every_tool
    missing = MCP_TOOLS.reject { |tool| shared_reference.include?(tool) }

    assert_empty missing
  end

  def test_reference_copies_are_identical_to_the_source
    drifted = EXPECTED_SKILLS.reject do |name|
      path = File.join(ROOT, "skills", name, "references", "pipecorn-reference.md")
      File.file?(path) && File.read(path, encoding: "UTF-8") == shared_reference
    end

    assert_empty drifted, "Run scripts/sync-references for: #{drifted.inspect}"
  end

  def test_skills_mentioning_a_spending_tool_require_confirmation
    unconfirmed = EXPECTED_SKILLS.select do |name|
      body = skill_body(name)
      SPENDING_TOOLS.any? { |tool| body.include?("pipecorn:#{tool}") } && body !~ /confirm|approv/i
    end

    assert_empty unconfirmed
  end

  def test_every_skill_has_an_openai_agent_manifest_pointing_at_the_server
    broken = EXPECTED_SKILLS.reject do |name|
      path = File.join(ROOT, "skills", name, "agents", "openai.yaml")
      next false unless File.file?(path)

      yaml = YAML.safe_load_file(path)
      yaml.dig("dependencies", "tools", 0, "url") == MCP_ENDPOINT &&
        yaml.dig("interface", "default_prompt").to_s.include?("$#{name}")
    end

    assert_empty broken
  end

  def test_every_skill_has_evals_with_triggers_and_routed_near_misses
    weak = EXPECTED_SKILLS.reject do |name|
      cases = read_json("evals/#{name}.json").fetch("cases")
      triggers = cases.count { |c| c["expect"] == "trigger" }
      near_misses = cases.select { |c| c["expect"] == "no_trigger" }
      triggers >= 4 && near_misses.size >= 2 && near_misses.all? { |c| c["note"] }
    end

    assert_empty weak
  end

  def test_eval_near_misses_route_to_existing_skills
    targets = EXPECTED_SKILLS.flat_map do |name|
      read_json("evals/#{name}.json").fetch("cases").filter_map { |c| c["note"] }
    end

    assert_empty targets.uniq - EXPECTED_SKILLS - ["none"]
  end

  def test_json_manifests_parse
    JSON_MANIFESTS.each { |path| assert_kind_of Hash, read_json(path) }
  end

  def test_versioned_manifests_share_the_release_version
    versions = VERSIONED_MANIFESTS.to_h { |path| [path, read_json(path).fetch("version")] }

    assert_equal VERSIONED_MANIFESTS.to_h { |path| [path, PACKAGE_VERSION] }, versions
  end

  def test_changelog_documents_the_current_release
    assert_match(/^## #{Regexp.escape(PACKAGE_VERSION)} — \d{4}-\d{2}-\d{2}$/, read("CHANGELOG.md"))
  end

  def test_portable_mcp_manifest_uses_streamable_http
    assert_equal({ "type" => "streamable-http", "url" => MCP_ENDPOINT }, read_json("mcp.json").dig("mcpServers", "pipecorn"))
  end

  def test_claude_code_mcp_manifest_uses_http
    assert_equal({ "type" => "http", "url" => MCP_ENDPOINT }, read_json(".mcp.json").dig("mcpServers", "pipecorn"))
  end

  def test_gemini_extension_uses_the_remote_endpoint
    assert_equal({ "httpUrl" => MCP_ENDPOINT }, read_json("gemini-extension.json").dig("mcpServers", "pipecorn"))
  end

  def test_manifests_carry_no_credentials
    leaks = JSON_MANIFESTS.select { |path| read(path) =~ /api[-_]?key"\s*:|x-api-key"\s*:|pc_(live|test)_/i }

    assert_empty leaks
  end

  def test_advertised_skill_counts_match_the_skills_shipped
    claims = (JSON_MANIFESTS + ["README.md"]).flat_map do |path|
      read(path).scan(/\b(\d+) (?:guided )?(?:agent )?(?:skills|workflows)\b/).flatten.map { |n| [path, n.to_i] }
    end

    assert_empty claims.reject { |_, n| n == EXPECTED_SKILLS.size }
  end

  def test_readme_lists_every_skill
    missing = EXPECTED_SKILLS.reject { |name| read("README.md").include?("`#{name}`") }

    assert_empty missing
  end

  def test_readme_documents_opt_out_and_privacy
    assert_includes read("README.md"), "contact@pipecorn.com"
  end

  def test_readme_links_the_privacy_policy
    assert_includes read("README.md"), "https://pipecorn.com/privacy-policy"
  end

  def test_outreach_honors_do_not_contact_signals
    assert_includes skill_body("pipecorn-outreach"),
      "Explicit opt-out, suppression and do-not-contact language in profile data must always be honored."
  end

  def test_sequence_screens_suppressed_contacts_before_pushing
    assert_includes skill_body("pipecorn-sequence"),
      "Before any push, exclude every contact with an explicit opt-out, suppression, or do-not-contact signal."
  end

  def test_sequence_reconfirms_when_the_eligible_count_changes
    assert_includes skill_body("pipecorn-sequence"),
      "If the eligible count changed, stop and ask again with the new count."
  end

  def test_crm_push_requires_explicit_confirmation
    assert_includes skill_body("pipecorn-crm"),
      "Before any push, get one explicit confirmation naming the tool, the campaign or list if any, and the exact lead count."
  end

  def test_talent_never_ranks_candidates
    assert_includes skill_body("pipecorn-talent"), "It never scores, ranks, screens or recommends candidates"
  end

  private

  def skill_names
    Dir[File.join(ROOT, "skills", "*", "SKILL.md")].map { |path| File.basename(File.dirname(path)) }.sort
  end

  def frontmatter(name)
    YAML.safe_load(skill_source(name)[/\A---\n(.*?)\n---\n/m, 1])
  end

  def skill_body(name)
    skill_source(name).sub(/\A---\n.*?\n---\n/m, "")
  end

  def skill_source(name)
    @skill_sources ||= {}
    @skill_sources[name] ||= read(File.join("skills", name, "SKILL.md"))
  end

  def referenced_tools(text)
    text.scan(/pipecorn:([a-z_]+)/).flatten.uniq
  end

  def shared_reference
    @shared_reference ||= read("shared/pipecorn-reference.md")
  end

  def read_json(path)
    JSON.parse(read(path))
  end

  def read(path)
    File.read(File.join(ROOT, path), encoding: "UTF-8")
  end
end
