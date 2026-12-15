#!/usr/bin/env bash
# Setup checks are strict; the student's interactive shell is not.
set -euo pipefail
lesson_source=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
lesson_work=${1:-$lesson_source}
[[ -d "$lesson_work" ]] || { printf '%s\n' '기존 실습 경로를 지정하십시오.' >&2; exit 2; }
command -v python3 >/dev/null || { printf '%s\n' 'Ubuntu의 python3가 필요합니다.' >&2; exit 2; }
[[ -f "$lesson_source/pka-bde-reference.json" && -f "$lesson_source/g16" ]] || { printf '%s\n' '실습 원자료와 실행기를 확인하십시오.' >&2; exit 2; }
export DFT_PKA_SOURCE="$lesson_source"
export PATH="$lesson_source:$PATH"
cd -- "$lesson_work"
# Do not propagate setup-only errexit, nounset or pipefail to the lesson.
export -n SHELLOPTS BASHOPTS
unset BASH_ENV ENV TMOUT PROMPT_COMMAND
set +e +u
set +o pipefail
lesson_shell() {
    exec bash --noprofile --rcfile <(cat <<'PKA_RC'
set +e +u
set +o pipefail
set -o noclobber
unset TMOUT PROMPT_COMMAND
PS1='[pKa-BDE \W]\$ '
shopt -s checkwinsize
run() { python3 -B "$DFT_PKA_SOURCE/g16" --pka-run "$@"; }
raw() { python3 -B "$DFT_PKA_SOURCE/g16" --pka-bde raw "$@"; }
direct() { python3 -B "$DFT_PKA_SOURCE/g16" --pka-bde direct "$@"; }
relative() { python3 -B "$DFT_PKA_SOURCE/g16" --pka-bde relative "$@"; }
bde() { python3 -B "$DFT_PKA_SOURCE/g16" --pka-bde bde "$@"; }
input.sh() { bash "$DFT_PKA_SOURCE/input.sh" "$@"; }
g16() { python3 -B "$DFT_PKA_SOURCE/g16" "$@"; }
export -f run raw direct relative bde input.sh g16
printf '%s\n' 'pKa / BDE 실습 환경' "실습 경로: $PWD" '입력 준비: input.sh phenol.xyz' '실행: g16 < phenol-opt.inp > phenol-opt.out (약 3.5초 후 원본 output 저장)' '원자료: raw phenol-opt-freq.out' '오류 후에도 프롬프트를 유지합니다. 종료: exit'
PKA_RC
    ) -i
}
# Keep terminal input attached when bootstrap code arrived through a pipe.
if ( : </dev/tty ) 2>/dev/null; then
    lesson_shell </dev/tty
else
    lesson_shell
fi
