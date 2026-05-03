class MongoNotificationLogger
  def initialize(notification_type:, meta: {})
    @collection = Mongoid.default_client[:notification_logs]
    @step_counter = 0
    @depth = 0
    @scope_stack = []  # tracks current nesting path e.g. ["transaction_loop:TXN-1", "container_loop:CNT-5"]

    @doc = {
      notification_type: notification_type,
      job_run_at: Time.now,
      meta: meta,
      execution_trace: [],       # ← NEW: ordered, depth-aware timeline of everything
      api_calls: [],
      data_extractions: [],
      branch_decisions: [],
      loop_traces: [],
      computed_values: {},
      condition_evaluations: {},
      notifications_sent: [],
      decision: {},
      skipped_reason: nil,
      timestamps: {
        created_at: Time.now,
        updated_at: Time.now
      }
    }
  end

  # ------------------------------------------------------------------
  # Scope management — call these to mark entering/exiting a nesting level
  # ------------------------------------------------------------------

  # Enter a nested scope (loop, branch block, etc.)
  # label: e.g. "transaction_loop", "container_loop", "copy_doc_branch"
  # id: identifier for this iteration/branch e.g. "TXN-001", "Container 2"
  def enter_scope(label, id: nil, context: {})
    scope_label = id ? "#{label}:#{id}" : label
    @scope_stack.push(scope_label)
    @depth += 1

    append_trace(
      type: "scope_enter",
      label: label,
      id: id,
      context: context
    )
  end

  # Exit the current nested scope
  def exit_scope(label: nil, summary: nil)
    exited = @scope_stack.pop
    @depth -= 1

    append_trace(
      type: "scope_exit",
      label: label || exited,
      summary: summary
    )
  end

  # ------------------------------------------------------------------
  # API call logging
  # ------------------------------------------------------------------

  def log_api(step:, endpoint:, method: "GET", request_payload: nil, response_body: nil, status: "success", full_url: nil, curl_command: nil)
    entry = {
      step: step,
      method: method,
      endpoint: endpoint,
      full_url: full_url,
      curl_command: curl_command,
      request_payload: request_payload,
      response_summary: truncate_response(response_body),
      status: status,
      timestamp: Time.now
    }
    @doc[:api_calls] << entry

    append_trace(type: "api_call", label: step, data: entry)
  end

  # ------------------------------------------------------------------
  # Branch decision logging
  # ------------------------------------------------------------------

  def log_branch(path:, condition_expression:, result:, branch_taken:, reason: nil, context: {})
    entry = {
      path: path,
      condition_expression: condition_expression,
      result: result,
      branch_taken: branch_taken,
      timestamp: Time.now
    }
    entry[:reason] = reason if reason
    entry[:context] = context if context.any?
    @doc[:branch_decisions] << entry

    append_trace(type: "branch", label: path, data: entry)
  end

  # ------------------------------------------------------------------
  # Data extraction logging
  # ------------------------------------------------------------------

  def log_data_extraction(source:, field:, value:, fallback_used: false, fallback_value: nil, description: nil)
    entry = {
      source: source,
      field: field,
      value: value,
      is_nil: value.nil?,
      is_empty: value.respond_to?(:empty?) ? value.empty? : false,
      fallback_used: fallback_used,
      timestamp: Time.now
    }
    entry[:fallback_value] = fallback_value if fallback_used
    entry[:description] = description if description
    @doc[:data_extractions] << entry

    append_trace(type: "data_extraction", label: "#{source}.#{field}", data: entry)
  end

  # ------------------------------------------------------------------
  # Loop iteration logging
  # ------------------------------------------------------------------

  def log_loop_iteration(loop_name:, index:, item_id: nil, action:, reason: nil, context: {})
    entry = {
      loop_name: loop_name,
      index: index,
      item_id: item_id,
      action: action,
      timestamp: Time.now
    }
    entry[:reason] = reason if reason
    entry[:context] = context if context.any?
    @doc[:loop_traces] << entry

    append_trace(type: "loop_iteration", label: "#{loop_name}[#{index}]", data: entry)
  end

  # ------------------------------------------------------------------
  # Computed values
  # ------------------------------------------------------------------

  def set_computed(key, value)
    @doc[:computed_values][key] = value
  end

  # ------------------------------------------------------------------
  # Condition evaluation
  # ------------------------------------------------------------------

  def evaluate_condition(group, name:, actual:, expected: true, description: nil, extra: {})
    passed = (actual == expected)
    condition_entry = {
      name: name,
      actual: actual,
      expected: expected,
      passed: passed
    }
    condition_entry[:description] = description if description
    condition_entry.merge!(extra) if extra.any?

    @doc[:condition_evaluations][group] ||= { conditions: [], all_passed: nil, triggered: false }
    @doc[:condition_evaluations][group][:conditions] << condition_entry

    append_trace(type: "condition", label: "#{group}.#{name}", data: { passed: passed, actual: actual, expected: expected })

    passed
  end

  def evaluate_range_condition(group, name:, actual:, min:, max:, description: nil)
    passed = actual >= min && actual <= max
    condition_entry = {
      name: name,
      actual: actual,
      range: [min, max],
      passed: passed
    }
    condition_entry[:description] = description if description

    @doc[:condition_evaluations][group] ||= { conditions: [], all_passed: nil, triggered: false }
    @doc[:condition_evaluations][group][:conditions] << condition_entry

    append_trace(type: "condition", label: "#{group}.#{name}", data: { passed: passed, actual: actual, range: [min, max] })

    passed
  end

  def evaluate_min_condition(group, name:, actual:, min:, description: nil)
    passed = actual >= min
    condition_entry = {
      name: name,
      actual: actual,
      minimum: min,
      passed: passed
    }
    condition_entry[:description] = description if description

    @doc[:condition_evaluations][group] ||= { conditions: [], all_passed: nil, triggered: false }
    @doc[:condition_evaluations][group][:conditions] << condition_entry

    append_trace(type: "condition", label: "#{group}.#{name}", data: { passed: passed, actual: actual, minimum: min })

    passed
  end

  def finalize_group(group, triggered:)
    return unless @doc[:condition_evaluations][group]
    conditions = @doc[:condition_evaluations][group][:conditions]
    all_passed = conditions.all? { |c| c[:passed] }
    failed = conditions.select { |c| !c[:passed] }.map { |c| c[:name] }

    @doc[:condition_evaluations][group][:all_passed] = all_passed
    @doc[:condition_evaluations][group][:triggered] = triggered
    @doc[:condition_evaluations][group][:failed_conditions] = failed if failed.any?

    append_trace(type: "condition_group_result", label: group.to_s, data: { all_passed: all_passed, triggered: triggered, failed_conditions: failed })
  end

  # ------------------------------------------------------------------
  # Notification logging
  # ------------------------------------------------------------------

  def log_notification(channel:, template:, sent:, reason: nil, dynamic_vars: nil)
    entry = {
      channel: channel,
      template: template,
      sent: sent,
      timestamp: Time.now
    }
    entry[:reason] = reason if reason
    entry[:dynamic_vars] = dynamic_vars if dynamic_vars
    @doc[:notifications_sent] << entry

    append_trace(type: "notification", label: "#{channel}:#{template}", data: { sent: sent, reason: reason })
  end

  # ------------------------------------------------------------------
  # Decision
  # ------------------------------------------------------------------

  def set_decision(pending_triggered:, reminder_triggered:, summary:, condition_variables: nil)
    @doc[:decision] = {
      pending_triggered: pending_triggered,
      reminder_triggered: reminder_triggered,
      summary: summary
    }
    @doc[:decision][:condition_variables] = condition_variables if condition_variables

    append_trace(type: "decision", label: "final_decision", data: @doc[:decision])
  end

  # ------------------------------------------------------------------
  # Skip / Meta
  # ------------------------------------------------------------------

  def set_skipped(reason)
    @doc[:skipped_reason] = reason
    append_trace(type: "skipped", label: "execution_skipped", data: { reason: reason })
  end

  def update_meta(fields)
    @doc[:meta].merge!(fields)
  end

  def doc
    @doc
  end

  # ------------------------------------------------------------------
  # Save
  # ------------------------------------------------------------------

  def save
    @doc[:timestamps][:updated_at] = Time.now
    @collection.insert_one(bson_safe(@doc))
  rescue => e
    Rails.logger.error "MongoNotificationLogger save failed: #{e.message}"
  end

  private

  # AWS DocumentDB rejects BSON Symbol type. Recursively convert symbols
  # (and symbol hash keys) to strings so the doc serializes as plain types.
  def bson_safe(value)
    case value
    when Hash
      value.each_with_object({}) { |(k, v), h| h[k.is_a?(Symbol) ? k.to_s : k] = bson_safe(v) }
    when Array
      value.map { |v| bson_safe(v) }
    when Symbol
      value.to_s
    else
      value
    end
  end

  # Append to execution_trace with nesting context
  def append_trace(type:, label:, data: nil, context: nil, id: nil, summary: nil)
    @step_counter += 1
    entry = {
      step_number: @step_counter,
      type: type,
      label: label,
      depth: @depth,
      scope_path: @scope_stack.dup,
      timestamp: Time.now
    }
    entry[:data] = data if data
    entry[:context] = context if context
    entry[:id] = id if id
    entry[:summary] = summary if summary
    @doc[:execution_trace] << entry
  end

  def truncate_response(response_body)
    return nil if response_body.nil?
    json = response_body.is_a?(String) ? response_body : response_body.to_json
    if json.length > 2000
      { _truncated: true, _size: json.length, _preview: json[0..500] }
    else
      response_body
    end
  end
end
