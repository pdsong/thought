defmodule Thought.Upload do
  @moduledoc """
  Handles file uploads to Cloudflare R2 via S3-compatible API.
  Configure R2 credentials via environment variables:
  - R2_ACCOUNT_ID
  - R2_ACCESS_KEY_ID
  - R2_SECRET_ACCESS_KEY
  - R2_BUCKET_NAME
  """

  @doc """
  Uploads a file to R2 and returns the public URL.
  Requires ExAws.S3 configuration to be set.
  """
  def upload_to_r2(file_path, object_key) do
    bucket = System.get_env("R2_BUCKET_NAME", "thought-uploads")

    file_path
    |> ExAws.S3.Upload.stream_file()
    |> ExAws.S3.upload(bucket, object_key, content_type: MIME.from_path(file_path))
    |> ExAws.request(r2_config())
    |> case do
      {:ok, _} ->
        account_id = System.get_env("R2_ACCOUNT_ID", "")
        url = "https://#{account_id}.r2.cloudflarestorage.com/#{bucket}/#{object_key}"
        {:ok, url}

      {:error, reason} ->
        {:error, reason}
    end
  end

  @doc """
  Generates a unique object key for an uploaded file.
  """
  def generate_key(filename) do
    uuid = Ecto.UUID.generate()
    ext = Path.extname(filename)
    "uploads/#{uuid}#{ext}"
  end

  defp r2_config do
    account_id = System.get_env("R2_ACCOUNT_ID", "")

    [
      access_key_id: System.get_env("R2_ACCESS_KEY_ID", ""),
      secret_access_key: System.get_env("R2_SECRET_ACCESS_KEY", ""),
      host: "#{account_id}.r2.cloudflarestorage.com",
      region: "auto"
    ]
  end
end
