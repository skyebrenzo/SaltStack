var TOU = {
    "key": "STARTUP_LEGAL_NOTICE",
    "version": "1",
    "text": "<p style=\"line-height: 150%;\"><span style=\"color: #595959;\">Symphony is a secure cloud-based communications platform that connects markets and individuals. Below are the GBM minimum standards of conduct. </span><strong><span style=\"color: red;\">You are responsible for meeting these at all times.</span></strong></p>\n" +
        "<p style=\"line-height: 150%;\">&nbsp;</p>\n" +
        "<p style=\"line-height: 150%;\"><strong><span style=\"color: red;\">DO</span></strong></p>\n" +
        "<ul>\n" +
        "<li style=\"margin-left: .5in; text-indent: -.25in; line-height: 150%; tab-stops: list .5in;\"><span style=\"color: #595959;\">Abide by GBM communications guidelines on the <strong>HSBC Standards &amp; Policies </strong>intranet, including but not limited to: </span>\n" +
        "<ul>\n" +
        "<li style=\"margin-left: 1.0in; text-indent: -.25in; line-height: 150%; tab-stops: list 1.0in;\"><a href=\"http://fim.ghq.hsbc/FIM/home.nsf/ByRef/UKWEAN6LEL16414209062017?Open&amp;language=EN\" target=\"_blank\">GBM FIM Communications Content Policy</a></li>\n" +
        "<li style=\"margin-left: 1.0in; text-indent: -.25in; line-height: 150%; tab-stops: list 1.0in;\"><a href=\"http://fim.ghq.hsbc/FIM/home.nsf/ByRef/UKWE78KNFL17254002112007?Open&amp;language=EN\" target=\"_blank\">Global Standards Manual on Electronic </a><a href=\"http://fim.ghq.hsbc/FIM/home.nsf/ByRef/UKWE78KNFL17254002112007?Open&amp;language=EN\" target=\"_blank\">Communications</a></li>\n" +
        "<li style=\"margin-left: 1.0in; text-indent: -.25in; line-height: 150%; tab-stops: list 1.0in;\"><a href=\"http://fim.ghq.hsbc/FIM/home.nsf/ByRef/EMEA75U9VU07425407082007?Open&amp;language=EN\" target=\"_blank\">Global Risk FIM &ndash; Information Control</a></li>\n" +
        "</ul>\n" +
        "</li>\n" +
        "<li style=\"margin-left: .5in; text-indent: -.25in; line-height: 150%; tab-stops: list .5in;\"><span style=\"color: #595959;\">Communicate in a professional, effective and timely manner.</span></li>\n" +
        "<li style=\"margin-left: .5in; text-indent: -.25in; line-height: 150%; tab-stops: list .5in;\"><span style=\"color: #595959;\">Use Symphony for business purposes only.</span></li>\n" +
        "<li style=\"margin-left: .5in; text-indent: -.25in; line-height: 150%; tab-stops: list .5in;\"><span style=\"color: #595959;\">Respect those that you communicate with at all times.</span></li>\n" +
        "<li style=\"margin-left: .5in; text-indent: -.25in; line-height: 150%; tab-stops: list .5in;\"><span style=\"color: #595959;\">All information must only be shared on a need-to-know basis.</span></li>\n" +
        "<li style=\"margin-left: .5in; text-indent: -.25in; line-height: 150%; tab-stops: list .5in;\"><span style=\"color: #595959;\">Double check you have selected the correct recipient before sending, especially for external communications.</span></li>\n" +
        "<li style=\"margin-left: .5in; text-indent: -.25in; line-height: 150%; tab-stops: list .5in;\"><span style=\"color: #595959;\">Report to your LM/RC/BIRO in case any inappropriate messages were sent.</span></li>\n" +
        "</ul>\n" +
        "<p style=\"line-height: 150%;\">&nbsp;</p>\n" +
        "<p style=\"line-height: 150%;\"><strong><span style=\"color: red;\">DO NOT</span></strong></p>\n" +
        "<ul>\n" +
        "<li style=\"margin-left: .5in; text-indent: -.25in; line-height: 150%; tab-stops: list .5in;\"><u><span style=\"color: red;\">Post any highly restricted data, or Material Non-Public Information (MNPI), customer or deal related information.</span></u></li>\n" +
        "<li style=\"margin-left: .5in; text-indent: -.25in; line-height: 150%; tab-stops: list .5in;\"><span style=\"color: red;\">Share confidential information with parties who do not have a need-to-know.</span></li>\n" +
        "<li style=\"margin-left: .5in; text-indent: -.25in; line-height: 150%; tab-stops: list .5in;\"><span style=\"color: red;\">Use Symphony to distribute attachments that contain sensitive information that would require (by policy) it to be protected by a password.</span></li>\n" +
        "<li style=\"margin-left: .5in; text-indent: -.25in; line-height: 150%; tab-stops: list .5in;\"><span style=\"color: red;\">Use Symphony for personal use. Use foul or inappropriate language. Make comments that could be interpreted as disrespectful or negative about someone.</span></li>\n" +
        "<li style=\"margin-left: .5in; text-indent: -.25in; line-height: 150%; tab-stops: list .5in;\"><span style=\"color: red;\">Do not attach any encrypted documents.</span></li>\n" +
        "</ul>\n" +
        "<p style=\"line-height: 150%;\"><span style=\"color: red;\">Any failure to adhere to HSBC policy, manuals and standards can result in disciplinary action, including termination.</span></p>\n" +
        "<p style=\"line-height: 150%;\"><strong>&nbsp;</strong></p>\n" +
        "<p style=\"line-height: 150%;\"><strong><span style=\"color: #595959;\">Chat messages are monitored by the HSBC Surveillance team and recorded.</span></strong></p>\n" +
        "<p style=\"line-height: 150%;\"><strong><span style=\"color: #595959;\">All messages created are permanent and cannot be deleted.</span></strong></p>",
    "active": true
}

function updateTOU() {
    if (!db.getCollection('legalnotices').findOne({"key": "STARTUP_LEGAL_NOTICE", "version": "1"})) {
        db.getCollection('legalnotices').insert(TOU);
    }
}

try {
    updateTOU();
    if (db.getCollection('legalnotices').findOne({"key": "STARTUP_LEGAL_NOTICE", "version": "1"})) {
        printjson({
            "response": true,
            "msg": "TOU updated",
            "data": null
        });
    } else {
        printjson({
            "response": true,
            "msg": "Failed to update TOU",
            "data": null
        });
    }
} catch (e) {
    printjson({
        "response": false,
        "msg": "Failed to update TOU",
        "data": "Caught exception: " + e
    });
}