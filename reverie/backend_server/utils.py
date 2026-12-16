"""Local configuration for the Generative Agents backend."""
import os

openai_api_key = os.environ.get("OPENROUTER_API_KEY", "foo")
openai_api_base = os.environ.get("OPENROUTER_API_BASE", "https://openrouter.ai/api/v1")
openrouter_chat_model = os.environ.get("OPENROUTER_CHAT_MODEL", "openrouter/free")
openrouter_reasoning_model = os.environ.get("OPENROUTER_REASONING_MODEL", openrouter_chat_model)
openrouter_embedding_model = os.environ.get(
    "OPENROUTER_EMBEDDING_MODEL", "openai/text-embedding-3-small"
)

maze_assets_loc = "../../environment/frontend_server/static_dirs/assets"
env_matrix = f"{maze_assets_loc}/the_ville/matrix"
env_visuals = f"{maze_assets_loc}/the_ville/visuals"
fs_storage = "../../environment/frontend_server/storage"
fs_temp_storage = "../../environment/frontend_server/temp_storage"
collision_block_id = "32125"
