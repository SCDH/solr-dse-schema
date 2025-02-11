<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema" exclude-result-prefixes="#all" version="3.0">

    <xsl:mode on-no-match="shallow-copy"/>

    <!-- make all text_ field types multiValued types -->
    <xsl:template match="fieldType[matches(@name, '^text_')]">
        <xsl:copy>
            <xsl:copy-of select="@* except @multiValued"/>
            <xsl:attribute name="multiValued">true</xsl:attribute>
            <xsl:apply-templates/>
        </xsl:copy>
    </xsl:template>

</xsl:stylesheet>
