<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema" exclude-result-prefixes="xs" version="3.0">

    <xsl:mode on-no-match="shallow-copy"/>

    <!-- for every text_* field type, make a html_* field type.
        The second predicate makes this template idempotent -->
    <xsl:template match="fieldType[matches(@name, '^text_')][let $name:=@name return not(//fieldType[@name eq replace($name, '^text', 'html')])]">
        <!-- copy the existing type -->
        <xsl:copy-of select="."/>
        <xsl:text>&#xa;  </xsl:text>
        <!-- make an html field -->
        <xsl:apply-templates mode="html-field" select="."/>
    </xsl:template>

    <xsl:mode name="html-field" on-no-match="shallow-copy"/>

    <xsl:template mode="html-field" match="fieldType/@name">
        <xsl:attribute name="name" select="replace(., '^text', 'html')"/>
    </xsl:template>

    <xsl:template mode="html-field" match="analyzer[not(@type)]">
        <analyzer type="index">
            <xsl:text>&#xa;      </xsl:text>
            <charFilter name="htmlStrip"/>
            <xsl:apply-templates mode="html-field"/>
        </analyzer>
        <xsl:text>&#xa;    </xsl:text>
        <analyzer type="query">
            <xsl:apply-templates mode="html-field"/>
        </analyzer>
    </xsl:template>

    <xsl:template mode="html-field" match="analyzer[@type eq 'index']">
        <xsl:copy>
            <xsl:copy-of select="@*"/>
            <xsl:text>&#xa;      </xsl:text>
            <charFilter name="htmlStrip"/>
            <xsl:apply-templates mode="html-field"/>
        </xsl:copy>
    </xsl:template>


    <!-- for every dynamic text field, make a dynamic html field.
        The second predicate makes this template idempotent -->
    <xsl:template match="dynamicField[matches(@type, '^text_') and matches(@name, 'txt')][let $name:=@name return not(//dynamicField[@name eq replace($name, 'txt', 'htm')])]">
        <!-- copy the existing dynamic field -->
        <xsl:copy-of select="."/>
        <xsl:text>&#xa;  </xsl:text>
        <!-- make a new dynamic html field -->
        <xsl:copy>
            <xsl:attribute name="name" select="replace(@name, 'txt', 'htm')"/>
            <xsl:attribute name="type" select="replace(@type, '^text', 'html')"/>
            <xsl:copy-of select="@* except (@type, @name)"/>
        </xsl:copy>
    </xsl:template>


    <!-- special fields.
        The second predicate makes this template idempotent -->
    <xsl:template match="field[@name eq '_text_'][not(//field[@name eq '_html_'])]">
        <!-- copy existing field -->
        <xsl:copy-of select="."/>
        <xsl:text>&#xa;  </xsl:text>
        <!-- make a new html field -->
        <xsl:copy>
            <xsl:attribute name="name" select="replace(@name, 'text', 'html')"/>
            <xsl:attribute name="type" select="replace(@type, 'text', 'html')"/>
            <xsl:copy-of select="@* except (@name, @type)"/>
        </xsl:copy>
    </xsl:template>

</xsl:stylesheet>
