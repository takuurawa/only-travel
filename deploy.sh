#!/bin/bash
# Only Travel - デプロイスクリプト
# GitHub Pages または Vercel にデプロイ

set -e

echo "🧳 Only Travel デプロイ"
echo "========================"

# デプロイ先を選択
if [ "$1" = "vercel" ]; then
    echo "→ Vercel にデプロイ中..."
    if ! command -v vercel &> /dev/null; then
        echo "vercel CLI がインストールされていません"
        echo "→ npm i -g vercel でインストールしてください"
        exit 1
    fi
    vercel --prod
    echo "✅ Vercel デプロイ完了"

elif [ "$1" = "ghpages" ]; then
    echo "→ GitHub Pages にデプロイ中..."

    # リモートが設定されているか確認
    if ! git remote get-url origin &> /dev/null; then
        echo "❌ リモートリポジトリが設定されていません"
        echo "→ gh repo create only-travel --public --source=. --push"
        echo "  を実行してリポジトリを作成してください"
        exit 1
    fi

    git add -A
    git commit -m "deploy: update site" --allow-empty
    git push origin main

    # GitHub Pages を有効化（gh CLI）
    REPO=$(gh repo view --json nameWithOwner -q .nameWithOwner 2>/dev/null || echo "")
    if [ -n "$REPO" ]; then
        gh api repos/$REPO/pages -X POST -f source.branch=main -f source.path="/" 2>/dev/null || true
        echo "✅ GitHub Pages デプロイ完了"
        echo "→ https://$(echo $REPO | cut -d/ -f1).github.io/$(echo $REPO | cut -d/ -f2)/"
    fi

else
    echo "使い方:"
    echo "  ./deploy.sh vercel    # Vercel にデプロイ"
    echo "  ./deploy.sh ghpages   # GitHub Pages にデプロイ"
    echo ""
    echo "事前準備:"
    echo "  Vercel:  npm i -g vercel && vercel login"
    echo "  GH Pages: gh repo create only-travel --public --source=. --push"
fi
