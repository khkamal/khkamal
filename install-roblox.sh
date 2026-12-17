#!/usr/bin/env bash
# Roblox story-production setup for Colab / Linux GPU
# Run: curl -fsSL "<URL>" | sh
set -u

echo "========================================"
echo " Roblox story-production setup start"
echo "========================================"

echo ""
echo "[1/6] apt update..."
apt update -y

echo ""
echo "[2/6] Installing Python packages..."
pip install moderngl glcontext numpy scipy Pillow

echo ""
echo "[3/6] Installing requirements.txt if present..."
if [ -f requirements.txt ]; then
  pip install -r requirements.txt
elif [ -f story-production/requirements.txt ]; then
  pip install -r story-production/requirements.txt
else
  echo "requirements.txt not found in current folder, skipped."
  echo "cd into story-production folder and run again if needed."
fi

echo ""
echo "[4/6] Installing nano..."
apt install -y nano

echo ""
echo "[5/6] GPU / EGL test 1, renderer info..."
export LD_LIBRARY_PATH=/usr/lib64-nvidia:${LD_LIBRARY_PATH:-}
export EGL_PLATFORM=surfaceless

python - <<'PY'
import moderngl
ctx = moderngl.create_standalone_context(backend="egl")
print("GL_VENDOR:", ctx.info.get("GL_VENDOR"))
print("GL_RENDERER:", ctx.info.get("GL_RENDERER"))
print("GL_VERSION:", ctx.info.get("GL_VERSION"))
PY
TEST1=$?

echo ""
echo "[6/6] GPU / EGL test 2, 100 render operations..."
python - <<'PY'
import moderngl
import time
ctx = moderngl.create_standalone_context(backend="egl")
tex = ctx.texture((4096, 4096), 4)
fbo = ctx.framebuffer(color_attachments=[tex])
start = time.time()
for i in range(100):
    fbo.use()
    ctx.clear(0.2, 0.4, 0.8, 1.0)
    ctx.finish()
print("100 GPU render operations:", round(time.time()-start, 3), "seconds")
print("Renderer:", ctx.info["GL_RENDERER"])
PY
TEST2=$?

echo ""
echo "========================================"
if [ "$TEST1" -eq 0 ] && [ "$TEST2" -eq 0 ]; then
  echo " Setup done. GPU EGL test PASSED."
else
  echo " Setup done, but GPU EGL test FAILED."
  echo " Check GPU runtime is selected, then run again:"
  echo " export LD_LIBRARY_PATH=/usr/lib64-nvidia:\$LD_LIBRARY_PATH"
  echo " export EGL_PLATFORM=surfaceless"
fi
echo ""
echo " Before render, run these two lines in your shell:"
echo " export LD_LIBRARY_PATH=/usr/lib64-nvidia:\$LD_LIBRARY_PATH"
echo " export EGL_PLATFORM=surfaceless"
echo "========================================"
