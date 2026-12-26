#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 2 ]; then
    echo "Usage: $0 <repo-root> <out-dir>" >&2
    exit 1
fi

repo_root="$(cd "$1" && pwd)"
mkdir -p "$2"
out_dir="$(cd "$2" && pwd)"

mkdir -p "$out_dir/kustomize" "$out_dir/helm"

cd "$repo_root"

KUBERNETES_VERSION="$(yq -r '.kubernetesVersion' talos/topf.yaml | sed 's/^v//')"

git ls-files 'kubernetes/**/kustomization.yaml' 'argocd/route/kustomization.yaml' |
    xargs -n1 dirname |
    sort |
    while IFS= read -r dir; do
        kustomize build "$dir" >"$out_dir/kustomize/${dir//\//_}.yaml"
    done

helm_tmp="$(mktemp -d)"
trap 'rm -rf "$helm_tmp"' EXIT
export HELM_CACHE_HOME="$helm_tmp/cache"
export HELM_CONFIG_HOME="$helm_tmp/config"
export HELM_DATA_HOME="$helm_tmp/data"

render_helm() {
    local out_file="$1"
    shift
    local attempt
    for attempt in 1 2 3; do
        if helm "$@" >"${out_file}.tmp"; then
            mv "${out_file}.tmp" "$out_file"
            return 0
        fi
        rm -f "${out_file}.tmp"
        if [ "$attempt" -lt 3 ]; then
            echo "helm template failed (attempt $attempt/3); retrying..." >&2
            sleep $((attempt * 3))
        fi
    done
    return 1
}

for f in argocd/apps/*.yaml argocd/setup/argocd.yaml; do
    [ -f "$f" ] || continue
    app="$(yq -r '.metadata.name // ""' "$f")"
    ns="$(yq -r '.spec.destination.namespace // "default"' "$f")"
    count="$(yq -r '(.spec.sources // []) | length' "$f")"
    for ((i = 0; i < count; i++)); do
        chart="$(yq -r ".spec.sources[$i].chart // \"\"" "$f")"
        [ -n "$chart" ] || continue
        repo="$(yq -r ".spec.sources[$i].repoURL" "$f")"
        ver="$(yq -r ".spec.sources[$i].targetRevision" "$f")"
        rel="$(yq -r ".spec.sources[$i].helm.releaseName // \"\"" "$f")"
        [ -n "$rel" ] || rel="$app"

        args=(template "$rel")
        if [[ "$repo" == http://* || "$repo" == https://* ]]; then
            args+=("$chart" --repo "$repo")
        else
            args+=("oci://${repo%/}/$chart")
        fi
        args+=(--version "$ver" --namespace "$ns" --kube-version "$KUBERNETES_VERSION" --skip-tests)

        while IFS= read -r vf; do
            [ -n "$vf" ] || continue
            vf="${vf#\$nidr0x-k8s-gitops/}"
            args+=(-f "$vf")
        done < <(yq -r ".spec.sources[$i].helm.valueFiles[]? // \"\"" "$f")

        while IFS= read -r kv; do
            [ -n "$kv" ] || continue
            args+=(--set "$kv")
        done < <(yq -r '.spec.sources['"$i"'].helm.parameters[]? | "\(.name)=\(.value)"' "$f")

        render_helm "$out_dir/helm/${app}-${i}.yaml" "${args[@]}"
    done
done
