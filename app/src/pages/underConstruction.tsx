import { css } from "@emotion/react";

import { Flex, Text } from "@phoenix/components";
import { Icons } from "@phoenix/components/icon";

export function UnderConstructionPage() {
  return (
    <Flex
      direction="column"
      alignItems="center"
      justifyContent="center"
      height="100%"
      css={css`
        padding: var(--ac-global-dimension-size-400);
        gap: var(--ac-global-dimension-size-200);
      `}
    >
      <Icons.SettingsOutline />
      <Text size="XL" color="text-900">
        Page Under Construction
      </Text>
      <Text size="M" color="text-700">
        This page is currently being developed. Please check back soon.
      </Text>
    </Flex>
  );
}