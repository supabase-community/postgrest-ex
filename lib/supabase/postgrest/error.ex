defmodule Supabase.PostgREST.Error do
  @moduledoc "Custom error parser for PostgREST"

  alias Supabase.Fetcher.Request
  alias Supabase.Fetcher.Response
  alias Supabase.HTTPErrorParser

  @behaviour Supabase.Error

  @impl true
  def from(%Response{body: body} = resp, %Request{} = ctx) when is_map(body) do
    metadata = Supabase.Error.make_default_http_metadata(ctx)

    metadata =
      Map.merge(metadata, %{
        resp_status: resp.status,
        database_error_hint: body_value(body, :hint),
        database_error_code: body_value(body, :code),
        database_error_detail: body_value(body, :details)
      })

    Supabase.Error.new(
      code: :database_error,
      message: body_value(body, :message),
      service: :database,
      metadata: metadata
    )
  end

  def from(%Response{} = resp, %Request{} = ctx) do
    HTTPErrorParser.from(resp, ctx)
  end

  defp body_value(body, key) do
    Map.get(body, Atom.to_string(key), Map.get(body, key))
  end
end
