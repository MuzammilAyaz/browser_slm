#!/usr/bin/env bash
# Serve the app over http:// so the browser treats it as a secure context for WebGPU.
# (Opening the file directly via file:// also works in Chrome/Edge.)

# from the folder containing the html
python3 -m http.server 8000
# then open http://localhost:8000/multi_model_agent_5.html

# or, if you prefer node:
# npx serve
