<?xml version="1.0" encoding="UTF-8"?>
<!-- Remove copy fields

See issue #3: Copy fields make update processors fail.
Instead of copy fields, we use a clone field update
processor which can be chained with other update processors.
-->
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema" exclude-result-prefixes="xs" version="3.0">

    <xsl:mode on-no-match="shallow-copy"/>

    <xsl:template match="copyField"/>

    <xsl:template match="schema/text()[preceding-sibling::node()[1][self::copyField]]"/>

</xsl:stylesheet>
