@echo off
for /f "delims=" %%r in ('git rev-parse --show-toplevel 2^>nul') do cd /d "%%r"
