# frozen_string_literal: true

require "cgi"
require "json"
require "stringio"
require "uri"
require "yaml"

RSpec.describe "OpenAPI parity" do
  let(:fixture_path) { File.expand_path("fixtures/openapi_operations.json", __dir__) }
  let(:operations) { JSON.parse(File.read(fixture_path)) }

  before do
    I10.api_key = "i10_live_parity_test"
  end

  def capture_call(&block)
    captured = nil
    fake_resp = double("HTTParty::Response",
                       body: '{"id":"id","object":"list","data":[]}',
                       parsed_response: { "id" => "id", "object" => "list", "data" => [] },
                       headers: { "content-type" => "application/json" })
    allow(HTTParty).to receive(:send) do |verb, url, options|
      captured = { verb: verb.to_s.upcase, url: url, options: options || {} }
      fake_resp
    end

    block.call
    captured
  end

  def extract_path_and_query(url, options)
    base = I10::Request::BASE_URL
    raise "Unexpected URL base: #{url}" unless url.start_with?(base)

    relative = "/#{url.delete_prefix(base)}"
    uri = URI.parse("https://parity.invalid#{relative}")
    query_keys = []
    if uri.query && !uri.query.empty?
      query_keys.concat(URI.decode_www_form(uri.query).map(&:first))
    end
    if options[:query].is_a?(Hash)
      query_keys.concat(options[:query].keys.map(&:to_s))
    end
    [uri.path, query_keys.uniq]
  end

  def extract_body_fields(options)
    body = options[:body]
    return [] if body.nil? || body.empty?

    content_type = (options[:headers] || {})["Content-Type"].to_s
    if content_type.start_with?("multipart/form-data")
      return body.to_s.scan(/Content-Disposition: form-data; name="([^"]+)"/).flatten.uniq
    end

    parsed = JSON.parse(body)
    case parsed
    when Hash
      parsed.keys
    when Array
      parsed.flat_map { |item| item.is_a?(Hash) ? item.keys : [] }.uniq
    else
      []
    end
  end

  def path_matches_template?(actual_path, template_path)
    pattern = Regexp.new("\\A#{Regexp.escape(template_path).gsub(/\\\{[^}]+\\\}/, "[^/]+")}\\z")
    pattern.match?(actual_path)
  end

  # Every distinct API operation mapped to an SDK invocation with representative parameters.
  def build_operation_probes
    id = "00000000-0000-4000-8000-000000000001"
    id2 = "00000000-0000-4000-8000-000000000002"
    id3 = "00000000-0000-4000-8000-000000000003"
    {
      # Emails (14)
      "POST /emails" => -> { I10::Emails.send({ from: "a@example.com", to: ["b@example.com"], subject: "Hi", html: "<p>Hi</p>", text: "Hi", cc: ["c@example.com"], bcc: ["d@example.com"], reply_to: "r@example.com", headers: { "X-Test" => "1" }, tags: [{ name: "k", value: "v" }], attachments: [{ filename: "a.txt", content: "aGVsbG8=" }], scheduled_at: "in 1 hour" }) },
      "GET /emails" => -> { I10::Emails.list(limit: 10, after: id) },
      "GET /emails/{email_id}" => -> { I10::Emails.get(id) },
      "PATCH /emails/{email_id}" => -> { I10::Emails.update(email_id: id, scheduled_at: "in 2 hours") },
      "POST /emails/{email_id}/cancel" => -> { I10::Emails.cancel(id) },
      "POST /emails/{email_id}/share" => -> { I10::Emails.share(id, expires_in: "24h") },
      "POST /emails/batch" => -> { I10::Batch.send([{ from: "a@example.com", to: ["b@example.com"], subject: "Hi", text: "Hi" }]) },
      "GET /emails/{email_id}/attachments" => -> { I10::Emails::Attachments.list(email_id: id, limit: 10) },
      "GET /emails/{email_id}/attachments/{attachment_id}" => -> { I10::Emails::Attachments.get(email_id: id, id: id2) },
      "GET /emails/receiving" => -> { I10::Emails::Receiving.list(limit: 10, to: ["in@example.com"]) },
      "GET /emails/receiving/{email_id}" => -> { I10::Emails::Receiving.get(id, html_format: "sanitized") },
      "GET /emails/receiving/{email_id}/attachments" => -> { I10::Emails::Receiving::Attachments.list(email_id: id, limit: 10) },
      "GET /emails/receiving/{email_id}/attachments/{attachment_id}" => -> { I10::Emails::Receiving::Attachments.get(email_id: id, id: id2) },
      "GET /emails/metrics" => -> { I10::Emails.metrics(start_date: "2026-01-01", end_date: "2026-01-02", granularity: "daily", metrics: ["sent"], dimensions: ["period"]) },

      # Domains (11)
      "POST /domains" => -> { I10::Domains.create(name: "example.com", region: "eu-central-1", custom_return_path: "send") },
      "GET /domains" => -> { I10::Domains.list(limit: 10) },
      "GET /domains/{domain_id}" => -> { I10::Domains.get(id) },
      "PATCH /domains/{domain_id}" => -> { I10::Domains.update(id: id, open_tracking: true, click_tracking: true, tls: "enforced") },
      "DELETE /domains/{domain_id}" => -> { I10::Domains.remove(id) },
      "POST /domains/{domain_id}/verify" => -> { I10::Domains.verify(id, scope: ["forge"]) },
      "POST /domains/{domain_id}/forge" => -> { I10::Domains::Forge.enable(id: id, custom_return_path: "send") },
      "GET /domains/{domain_id}/connect-link" => -> { I10::Domains.get_connect_link(id) },
      "POST /domains/claim" => -> { I10::Domains::Claims.create(name: "example.com") },
      "GET /domains/{domain_id}/claim" => -> { I10::Domains::Claims.get(id) },
      "POST /domains/{domain_id}/claim/verify" => -> { I10::Domains::Claims.verify(id) },

      # API Keys (4)
      "POST /api-keys" => -> { I10::ApiKeys.create(name: "Key", permission: "full_access") },
      "GET /api-keys" => -> { I10::ApiKeys.list(limit: 10) },
      "PATCH /api-keys/{api_key_id}" => -> { I10::ApiKeys.update(id: id, name: "Renamed") },
      "DELETE /api-keys/{api_key_id}" => -> { I10::ApiKeys.remove(id) },

      # OAuth Grants (2)
      "GET /oauth/grants" => -> { I10::OAuthGrants.list(limit: 10) },
      "DELETE /oauth/grants/{oauth_grant_id}" => -> { I10::OAuthGrants.revoke(id) },

      # Security Checks (4)
      "GET /security-checks" => -> { I10::SecurityChecks.list },
      "POST /security-checks/recheck" => -> { I10::SecurityChecks.recheck },
      "GET /security-checks/{security_check_id}" => -> { I10::SecurityChecks.get("team.mfa_required") },
      "GET /security-checks/{security_check_id}/findings" => -> { I10::SecurityChecks.list_findings("team.mfa_required") },

      # Templates (7)
      "POST /templates" => -> { I10::Templates.create(name: "Welcome", html: "<p>Hi</p>", subject: "Hi") },
      "GET /templates" => -> { I10::Templates.list(limit: 10) },
      "GET /templates/{id}" => -> { I10::Templates.get(id) },
      "PATCH /templates/{id}" => -> { I10::Templates.update(id, name: "Updated", html: "<p>New</p>") },
      "DELETE /templates/{id}" => -> { I10::Templates.remove(id) },
      "POST /templates/{id}/publish" => -> { I10::Templates.publish(id) },
      "POST /templates/{id}/duplicate" => -> { I10::Templates.duplicate(id) },

      # Contacts & Imports (8)
      "POST /contacts" => -> { I10::Contacts.create(email: "a@example.com", first_name: "Ada", last_name: "Lovelace", unsubscribed: false) },
      "GET /contacts" => -> { I10::Contacts.list(limit: 10) },
      "POST /contacts/imports" => -> { I10::Contacts::Imports.create(file: StringIO.new("email\na@example.com\n"), on_conflict: "skip") },
      "GET /contacts/imports" => -> { I10::Contacts::Imports.list(limit: 10) },
      "GET /contacts/imports/{id}" => -> { I10::Contacts::Imports.get(id) },
      "GET /contacts/{id}" => -> { I10::Contacts.get(id: id) },
      "PATCH /contacts/{id}" => -> { I10::Contacts.update(id: id, first_name: "Ada", unsubscribed: false) },
      "DELETE /contacts/{id}" => -> { I10::Contacts.remove(id: id) },

      # Broadcasts (10)
      "POST /broadcasts" => -> { I10::Broadcasts.create(segment_id: id, from: "a@example.com", subject: "News", html: "<p>Hi</p>") },
      "GET /broadcasts" => -> { I10::Broadcasts.list(limit: 10) },
      "DELETE /broadcasts/{id}" => -> { I10::Broadcasts.remove(id) },
      "GET /broadcasts/{id}" => -> { I10::Broadcasts.get(id) },
      "PATCH /broadcasts/{id}" => -> { I10::Broadcasts.update(broadcast_id: id, subject: "Updated", html: "<p>New</p>") },
      "POST /broadcasts/{id}/send" => -> { I10::Broadcasts.send(broadcast_id: id, scheduled_at: "in 1 hour") },
      "POST /broadcasts/{id}/cancel" => -> { I10::Broadcasts.cancel(id) },
      "POST /broadcasts/{id}/duplicate" => -> { I10::Broadcasts.duplicate(id) },
      "GET /broadcasts/{id}/recipients" => -> { I10::Broadcasts.recipients(id, type: "delivered", limit: 10) },
      "GET /broadcasts/{id}/clicked-links" => -> { I10::Broadcasts.clicked_links(id, limit: 10) },

      # Webhooks (10)
      "POST /webhooks" => -> { I10::Webhooks.create(endpoint: "https://example.com/hook", events: ["email.sent"]) },
      "GET /webhooks" => -> { I10::Webhooks.list(limit: 10) },
      "GET /webhooks/{webhook_id}" => -> { I10::Webhooks.get(id) },
      "PATCH /webhooks/{webhook_id}" => -> { I10::Webhooks.update(webhook_id: id, endpoint: "https://example.com/hook2", status: "enabled") },
      "DELETE /webhooks/{webhook_id}" => -> { I10::Webhooks.remove(id) },
      "POST /webhooks/{webhook_id}/signing-secret/rotate" => -> { I10::Webhooks.rotate_signing_secret(id) },
      "GET /webhooks/{webhook_id}/events" => -> { I10::Webhooks.list_events(id, limit: 10) },
      "GET /webhooks/{webhook_id}/events/{event_id}" => -> { I10::Webhooks.get_event(id, id2) },
      "POST /webhooks/{webhook_id}/events/{event_id}/replay" => -> { I10::Webhooks.replay_event(id, id2) },
      "GET /webhooks/{webhook_id}/events/{event_id}/attempts" => -> { I10::Webhooks.list_event_attempts(id, id2, limit: 10) },

      # Segments (6)
      "POST /segments" => -> { I10::Segments.create(name: "VIP") },
      "GET /segments" => -> { I10::Segments.list(limit: 10) },
      "GET /segments/{id}" => -> { I10::Segments.get(id) },
      "PATCH /segments/{id}" => -> { I10::Segments.update(segment_id: id, name: "VIP2") },
      "DELETE /segments/{id}" => -> { I10::Segments.remove(id) },
      "GET /segments/{id}/contacts" => -> { I10::Contacts.list(segment_id: id, limit: 10) },

      # Topics (5)
      "POST /topics" => -> { I10::Topics.create(name: "Updates", default_subscription: "opt_in") },
      "GET /topics" => -> { I10::Topics.list(limit: 10) },
      "GET /topics/{id}" => -> { I10::Topics.get(id) },
      "PATCH /topics/{id}" => -> { I10::Topics.update(topic_id: id, name: "Product Updates", description: "Release notes") },
      "DELETE /topics/{id}" => -> { I10::Topics.remove(id) },

      # Contact Properties (5)
      "POST /contact-properties" => -> { I10::ContactProperties.create(key: "plan", type: "string", fallback_value: "free") },
      "GET /contact-properties" => -> { I10::ContactProperties.list(limit: 10) },
      "GET /contact-properties/{id}" => -> { I10::ContactProperties.get(id) },
      "PATCH /contact-properties/{id}" => -> { I10::ContactProperties.update(id: id, fallback_value: "pro") },
      "DELETE /contact-properties/{id}" => -> { I10::ContactProperties.remove(id) },

      # Contact Segments & Topics (5)
      "GET /contacts/{contact_id}/segments" => -> { I10::Contacts::Segments.list(contact_id: id, limit: 10) },
      "POST /contacts/{contact_id}/segments/{segment_id}" => -> { I10::Contacts::Segments.add(contact_id: id, segment_id: id2) },
      "DELETE /contacts/{contact_id}/segments/{segment_id}" => -> { I10::Contacts::Segments.remove(contact_id: id, segment_id: id2) },
      "GET /contacts/{contact_id}/topics" => -> { I10::Contacts::Topics.list(id: id, limit: 10) },
      "PATCH /contacts/{contact_id}/topics" => -> { I10::Contacts::Topics.update(id: id, topics: [{ id: id2, subscription: "opt_in" }]) },

      # Logs (2)
      "GET /logs" => -> { I10::Logs.list(limit: 10) },
      "GET /logs/{log_id}" => -> { I10::Logs.get(id) },

      # Automations & Runs (11)
      "POST /automations" => -> { I10::Automations.create(name: "Welcome", steps: [], connections: []) },
      "GET /automations" => -> { I10::Automations.list(limit: 10, status: "enabled") },
      "GET /automations/{automation_id}" => -> { I10::Automations.get(id) },
      "PATCH /automations/{automation_id}" => -> { I10::Automations.update(automation_id: id, name: "Welcome 2", status: "enabled") },
      "DELETE /automations/{automation_id}" => -> { I10::Automations.remove(id) },
      "POST /automations/{automation_id}/duplicate" => -> { I10::Automations.duplicate(id) },
      "POST /automations/{automation_id}/stop" => -> { I10::Automations.stop(id, drain: true) },
      "GET /automations/{automation_id}/runs" => -> { I10::Automations::Runs.list(id, limit: 10, status: %w[running failed]) },
      "GET /automations/{automation_id}/runs/{run_id}" => -> { I10::Automations::Runs.get(id, id2) },
      "POST /automations/{automation_id}/runs/{run_id}/cancel" => -> { I10::Automations::Runs.cancel(id, id2) },
      "POST /automations/{automation_id}/runs/{run_id}/retry" => -> { I10::Automations::Runs.retry(id, id2) },

      # Events (6)
      "POST /events" => -> { I10::Events.create(name: "user.signed_up") },
      "GET /events" => -> { I10::Events.list(limit: 10) },
      "POST /events/send" => -> { I10::Events.send({ event: "user.signed_up", email: "a@example.com" }) },
      "GET /events/{identifier}" => -> { I10::Events.get("user.signed_up") },
      "PATCH /events/{identifier}" => -> { I10::Events.update(identifier: "user.signed_up", schema: nil) },
      "DELETE /events/{identifier}" => -> { I10::Events.remove("user.signed_up") },

      # Suppressions (6)
      "POST /suppressions" => -> { I10::Suppressions.add(email: "a@example.com") },
      "GET /suppressions" => -> { I10::Suppressions.list(limit: 10) },
      "POST /suppressions/batch/add" => -> { I10::Suppressions::Batch.add(emails: ["a@example.com"]) },
      "POST /suppressions/batch/remove" => -> { I10::Suppressions::Batch.remove(emails: ["a@example.com"]) },
      "GET /suppressions/{suppression}" => -> { I10::Suppressions.get("a@example.com") },
      "DELETE /suppressions/{suppression}" => -> { I10::Suppressions.remove("a@example.com") },

      # Usage (1)
      "GET /usage" => -> { I10::Usage.get },

      # Inboxes (29)
      "POST /inboxes" => -> { I10::Inboxes.create(email_address: "support@example.com", name: "Support") },
      "GET /inboxes" => -> { I10::Inboxes.list(limit: 10) },
      "GET /inboxes/{inbox_id}" => -> { I10::Inboxes.get(id) },
      "PATCH /inboxes/{inbox_id}" => -> { I10::Inboxes.update(inbox_id: id, name: "Helpdesk") },
      "DELETE /inboxes/{inbox_id}" => -> { I10::Inboxes.remove(id) },
      "GET /inboxes/{inbox_id}/agent" => -> { I10::Inboxes::Agent.get(inbox_id: id) },
      "PATCH /inboxes/{inbox_id}/agent" => -> { I10::Inboxes::Agent.update(inbox_id: id, tone: "concise_casual") },
      "GET /inboxes/{inbox_id}/labels" => -> { I10::Inboxes::Labels.list(inbox_id: id) },
      "POST /inboxes/{inbox_id}/labels" => -> { I10::Inboxes::Labels.create(inbox_id: id, name: "Billing") },
      "PATCH /inboxes/{inbox_id}/labels/{label_id}" => -> { I10::Inboxes::Labels.update(inbox_id: id, label_id: id2, name: "Refunds") },
      "DELETE /inboxes/{inbox_id}/labels/{label_id}" => -> { I10::Inboxes::Labels.remove(inbox_id: id, label_id: id2) },
      "GET /inboxes/{inbox_id}/threads" => -> { I10::Inboxes::Threads.list(inbox_id: id, limit: 10, folders: ["inbox"]) },
      "GET /inboxes/{inbox_id}/threads/search" => -> { I10::Inboxes::Threads.search(inbox_id: id, query: "invoice", limit: 10) },
      "GET /inboxes/{inbox_id}/threads/{thread_id}" => -> { I10::Inboxes::Threads.get(inbox_id: id, thread_id: id2) },
      "PATCH /inboxes/{inbox_id}/threads/{thread_id}" => -> { I10::Inboxes::Threads.update(inbox_id: id, thread_id: id2, read: true) },
      "DELETE /inboxes/{inbox_id}/threads/{thread_id}" => -> { I10::Inboxes::Threads.remove(inbox_id: id, thread_id: id2) },
      "POST /inboxes/{inbox_id}/threads/{thread_id}/labels" => -> { I10::Inboxes::Threads::Labels.add(inbox_id: id, thread_id: id2, labels: [id3]) },
      "PUT /inboxes/{inbox_id}/threads/{thread_id}/labels" => -> { I10::Inboxes::Threads::Labels.set(inbox_id: id, thread_id: id2, labels: [id3]) },
      "DELETE /inboxes/{inbox_id}/threads/{thread_id}/labels/{label_id}" => -> { I10::Inboxes::Threads::Labels.remove(inbox_id: id, thread_id: id2, label_id: id3) },
      "GET /inboxes/{inbox_id}/threads/{thread_id}/emails" => -> { I10::Inboxes::Threads::Emails.list(inbox_id: id, thread_id: id2, limit: 10) },
      "GET /inboxes/{inbox_id}/threads/{thread_id}/emails/{email_id}" => -> { I10::Inboxes::Threads::Emails.get(inbox_id: id, thread_id: id2, email_id: id3) },
      "POST /inboxes/{inbox_id}/threads/{thread_id}/emails/{email_id}/reply" => -> { I10::Inboxes::Threads::Emails.reply({ inbox_id: id, thread_id: id2, email_id: id3, text: "Thanks" }) },
      "POST /inboxes/{inbox_id}/threads/{thread_id}/emails/{email_id}/forward" => -> { I10::Inboxes::Threads::Emails.forward({ inbox_id: id, thread_id: id2, email_id: id3, to: "b@example.com" }) },
      "GET /inboxes/{inbox_id}/drafts" => -> { I10::Inboxes::Drafts.list(inbox_id: id, limit: 10) },
      "POST /inboxes/{inbox_id}/drafts" => -> { I10::Inboxes::Drafts.create({ inbox_id: id, to: ["b@example.com"], subject: "Draft", text: "Hello" }) },
      "GET /inboxes/{inbox_id}/drafts/{draft_id}" => -> { I10::Inboxes::Drafts.get(inbox_id: id, draft_id: id2) },
      "PATCH /inboxes/{inbox_id}/drafts/{draft_id}" => -> { I10::Inboxes::Drafts.update(inbox_id: id, draft_id: id2, subject: "Updated") },
      "DELETE /inboxes/{inbox_id}/drafts/{draft_id}" => -> { I10::Inboxes::Drafts.remove(inbox_id: id, draft_id: id2) },
      "POST /inboxes/{inbox_id}/drafts/{draft_id}/send" => -> { I10::Inboxes::Drafts.send({ inbox_id: id, draft_id: id2, headers: { "X-Test" => "1" } }) }
    }
  end

  it "covers every non-audience operation in the 150-operation OpenAPI spec with matching method, path, query, and body fields" do
    probes = build_operation_probes
    audience_ops = [
      "POST /audiences",
      "GET /audiences",
      "GET /audiences/{id}",
      "DELETE /audiences/{id}"
    ]

    expected_ops = operations.keys - audience_ops
    expect(probes.keys).to match_array(expected_ops)

    mismatches = []

    probes.each do |op_key, probe|
      spec = operations.fetch(op_key)
      captured = capture_call(&probe)
      actual_path, actual_query = extract_path_and_query(captured[:url], captured[:options])
      actual_body_fields = extract_body_fields(captured[:options])

      unless captured[:verb] == spec["method"]
        mismatches << "#{op_key}: expected method #{spec['method']}, got #{captured[:verb]}"
      end

      unless path_matches_template?(actual_path, spec["path"])
        mismatches << "#{op_key}: path #{actual_path.inspect} does not match template #{spec['path'].inspect}"
      end

      unexpected_query = actual_query - spec["query_params"]
      unless unexpected_query.empty?
        mismatches << "#{op_key}: unexpected query params #{unexpected_query.inspect} (allowed: #{spec['query_params'].inspect})"
      end

      unexpected_body = actual_body_fields - spec["body_fields"]
      unless unexpected_body.empty?
        mismatches << "#{op_key}: unexpected body fields #{unexpected_body.inspect} (allowed: #{spec['body_fields'].inspect})"
      end
    end

    expect(mismatches).to be_empty, "OpenAPI parity mismatches:\n#{mismatches.join("\n")}"
  end

  it "aliases deprecated I10::Audiences to I10::Segments for all 4 audience operations" do
    expect(I10::Audiences).to eq(I10::Segments)
    expect(capture_call { I10::Audiences.create(name: "A") }[:verb]).to eq("POST")
    expect(capture_call { I10::Audiences.list }[:verb]).to eq("GET")
    expect(capture_call { I10::Audiences.get("aud_1") }[:verb]).to eq("GET")
    expect(capture_call { I10::Audiences.remove("aud_1") }[:verb]).to eq("DELETE")
  end

  it "matches an external OpenAPI YAML spec when OPENAPI_SPEC_PATH is set" do
    spec_path = ENV["OPENAPI_SPEC_PATH"]
    next unless spec_path && File.exist?(spec_path)

    yaml = YAML.safe_load(File.read(spec_path))
    yaml_ops = yaml.fetch("paths").flat_map do |path, methods|
      %w[get post put patch delete].select { |m| methods.key?(m) }.map { |m| "#{m.upcase} #{path}" }
    end

    missing = yaml_ops - operations.keys
    expect(missing).to be_empty, "Fixture is missing operations from #{spec_path}: #{missing.inspect}"
  end

  it "omits unset optional fields and preserves explicit nil for clear-value fields" do
    captured = capture_call do
      I10::Emails.send({
        from: "a@example.com",
        to: ["b@example.com"],
        subject: "Hi",
        text: "Plain"
      })
    end
    expect(JSON.parse(captured[:options][:body])).to eq(
      "from" => "a@example.com",
      "to" => ["b@example.com"],
      "subject" => "Hi",
      "text" => "Plain"
    )

    prop_captured = capture_call do
      I10::ContactProperties.update(id: "prop_1", fallback_value: nil)
    end
    expect(JSON.parse(prop_captured[:options][:body])).to eq("fallback_value" => nil)

    event_captured = capture_call do
      I10::Events.update(identifier: "user.signed_up", schema: nil)
    end
    expect(JSON.parse(event_captured[:options][:body])).to eq("schema" => nil)

    broadcast_captured = capture_call do
      I10::Broadcasts.update(broadcast_id: "bc_1", topic_id: nil)
    end
    expect(JSON.parse(broadcast_captured[:options][:body])).to eq("topic_id" => nil)
  end
end
