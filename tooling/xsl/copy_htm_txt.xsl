<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema" exclude-result-prefixes="#all" version="3.0">

    <xsl:mode on-no-match="shallow-copy"/>

    <xsl:param name="max-chars" as="xs:integer?" select="()"/>

    <xsl:param name="anything-field-name" as="xs:string" select="'all'"/>

    <xsl:param name="any-tokens-field-name" as="xs:string?" select="'all-tokens'"/>

    <xsl:template match="dynamicField[matches(@name, '^\*_htm($|_)')][matches(@type, 'html')]">
        <!-- copy existing field -->
        <xsl:copy-of select="."/>
        <!-- derive field -->
        <xsl:text>&#xa;  </xsl:text>
        <dynamicField>
            <xsl:attribute name="name" select="replace(@name, '_htm', '_hts')"/>
            <xsl:attribute name="type" select="replace(@type, 'html', 'text')"/>
            <xsl:copy-of select="@* except (@name, @type)"/>
        </dynamicField>
        <xsl:text>&#xa;  </xsl:text>
        <copyField>
            <xsl:attribute name="source" select="@name"/>
            <xsl:attribute name="dest" select="replace(@name, '_htm', '_hts')"/>
            <xsl:if test="$max-chars">
                <xsl:attribute name="maxChars" select="$max-chars"/>
            </xsl:if>
        </copyField>
        <xsl:text>&#xa;  </xsl:text>
        <field>
            <xsl:attribute name="name" select="replace(@name, '^\*_htm', $anything-field-name)"/>
            <xsl:attribute name="type" select="replace(@type, 'html', 'text')"/>
            <xsl:copy-of select="@* except (@name, @type)"/>
        </field>
        <xsl:text>&#xa;  </xsl:text>
        <copyField>
            <xsl:attribute name="source" select="replace(@name, '_htm', '_txt')"/>
            <xsl:attribute name="dest" select="replace(@name, '^\*_htm', $anything-field-name)"/>
            <xsl:if test="$max-chars">
                <xsl:attribute name="maxChars" select="$max-chars"/>
            </xsl:if>
        </copyField>
        <xsl:text>&#xa;  </xsl:text>
        <copyField>
            <xsl:attribute name="source" select="@name"/>
            <xsl:attribute name="dest" select="replace(@name, '^\*_htm', $anything-field-name)"/>
            <xsl:if test="$max-chars">
                <xsl:attribute name="maxChars" select="$max-chars"/>
            </xsl:if>
        </copyField>
        <xsl:if test="$any-tokens-field-name">
            <xsl:text>&#xa;  </xsl:text>
            <copyField>
                <xsl:attribute name="source" select="replace(@name, '_htm', '_txt')"/>
                <xsl:attribute name="dest">all-tokens</xsl:attribute>
                <xsl:if test="$max-chars">
                    <xsl:attribute name="maxChars" select="$max-chars"/>
                </xsl:if>
            </copyField>
            <xsl:text>&#xa;  </xsl:text>
            <copyField>
                <xsl:attribute name="source" select="@name"/>
                <xsl:attribute name="dest">all-tokens</xsl:attribute>
                <xsl:if test="$max-chars">
                    <xsl:attribute name="maxChars" select="$max-chars"/>
                </xsl:if>
            </copyField>
        </xsl:if>
    </xsl:template>

</xsl:stylesheet>
