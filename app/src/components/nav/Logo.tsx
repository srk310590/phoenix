import { css } from "@emotion/react";

export function Logo(props: { size?: number }) {
  const { size = 34 } = props;
  return (
    <img
      src="/bns.png"
      alt="Mission Control"
      width={size}
      height={size}
      css={css`
        display: block;
        object-fit: contain;
      `}
    />
  );
}

export function LogoText({ className }: { className?: string }) {
  return (
    <span
      className={className}
      css={css`
        color: var(--ac-global-text-color-900);
        font-size: 1rem;
        font-weight: 600;
        white-space: nowrap;
      `}
    >
      Mission Control
    </span>
  );
}