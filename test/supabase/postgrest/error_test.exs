defmodule Supabase.PostgREST.ErrorTest do
  use ExUnit.Case, async: true

  alias Supabase.Fetcher.Request
  alias Supabase.Fetcher.Response
  alias Supabase.PostgREST.Error

  setup do
    client = Supabase.init_client!("http://example.com", "test-key")
    request = Request.new(client) |> Request.with_database_url("")
    {:ok, %{request: request}}
  end

  test "parses string-keyed database error fields", %{request: request} do
    body = %{
      "message" => "duplicate key",
      "code" => "23505",
      "hint" => "try another id",
      "details" => "Key (id) already exists."
    }

    response = %Response{status: 400, headers: [], body: body}

    assert %Supabase.Error{
             code: :database_error,
             message: "duplicate key",
             service: :database,
             metadata: %{
               database_error_hint: "try another id",
               database_error_code: "23505",
               database_error_detail: "Key (id) already exists."
             }
           } = Error.from(response, request)
  end

  test "parses atom-keyed database error fields", %{request: request} do
    body = %{
      message: "duplicate key",
      code: "23505",
      hint: "try another id",
      details: "Key (id) already exists."
    }

    response = %Response{status: 400, headers: [], body: body}

    assert %Supabase.Error{
             code: :database_error,
             message: "duplicate key",
             service: :database,
             metadata: %{
               database_error_hint: "try another id",
               database_error_code: "23505",
               database_error_detail: "Key (id) already exists."
             }
           } = Error.from(response, request)
  end

  test "prefers string keys when both string and atom keys are present", %{request: request} do
    body = %{
      "message" => "string message",
      :message => "atom message",
      "code" => "string code",
      :code => "atom code"
    }

    response = %Response{status: 400, headers: [], body: body}

    assert %Supabase.Error{
             code: :database_error,
             message: "string message",
             metadata: %{database_error_code: "string code"}
           } = Error.from(response, request)
  end

  test "delegates non-map bodies to the HTTP error parser", %{request: request} do
    response = %Response{status: 400, headers: [], body: "bad gateway"}

    assert %Supabase.Error{
             code: :bad_request,
             metadata: %{resp_body: "bad gateway"}
           } = Error.from(response, request)
  end
end
