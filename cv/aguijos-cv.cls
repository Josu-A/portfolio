%% aguijos-cv.cls - CV design for Josu Aguinaga Bengoetxea
%% Layout from the candidate's sketch: contact grid on top, name and title,
%% personal details, photo top right, profile, then sections. Colours and
%% type match aguijos.dev (teal #2B8073, IBM Plex Sans).
%%
%% Used by es.tex, en.tex and eu.tex. Personal data (name, contact,
%% photo) lives in personal.tex, which this class loads automatically.
%% Build with `latexmk` in this folder (lualatex, via latexmkrc).
%%
%% Language file interface
%%   preamble:  \cvjobtitle{..}  \cvage{..}  \cvlocation{..}
%%   body:      \makeheader  \profile{..}  \cvsection[note]{Heading}
%%              \entry{title}{dates}{meta line}{body}  \bodytext{..}  \middot
%%              \begin{cvgrid} Label & text \gridrow ... \end{cvgrid}
%%              \languages{\lang{Name}{level} \lang{Name}{level} ...}
%%              \link{url}{text}
\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{aguijos-cv}[2026/12/01 aguijos CV design]
\LoadClass[10pt,a4paper]{article}

\RequirePackage[a4paper,left=16mm,right=16mm,top=14mm,bottom=17mm,footskip=9mm]{geometry}
\RequirePackage{fontspec}
\RequirePackage[protrusion=true,expansion=true]{microtype} % glyph stretch (up to 2%) + punctuation overhang at margins
\RequirePackage{xcolor}
\RequirePackage{graphicx}
\RequirePackage{tikz}
\RequirePackage{array}
\RequirePackage{tabularx}
\RequirePackage{enumitem}
\RequirePackage{fontawesome5}
\RequirePackage{fancyhdr}
\RequirePackage{lastpage}
\RequirePackage{needspace}
\RequirePackage[hidelinks]{hyperref}

% ------------------------------------------------------------
%  Colours (aguijos.dev palette)
% ------------------------------------------------------------
\definecolor{ink}{HTML}{131515}     % name, titles
\definecolor{body}{HTML}{2B2C28}    % running text
\definecolor{muted}{HTML}{5E6866}   % meta lines, contact text
\definecolor{accent}{HTML}{2B8073}  % headings, icons, dates, links
\definecolor{hair}{HTML}{BFDCD7}    % heading rules

% ------------------------------------------------------------
%  Type: IBM Plex Sans (+ Condensed for headings), ships with TeX Live
% ------------------------------------------------------------
\setmainfont{IBMPlexSans}[
  Extension=.otf, UprightFont=*-Regular, BoldFont=*-SemiBold,
  ItalicFont=*-Italic, BoldItalicFont=*-SemiBoldItalic]
\setsansfont{IBMPlexSans}[
  Extension=.otf, UprightFont=*-Regular, BoldFont=*-SemiBold,
  ItalicFont=*-Italic, BoldItalicFont=*-SemiBoldItalic]
\newfontfamily\namefont{IBMPlexSans-SemiBold.otf}
\newfontfamily\jobtitlefont{IBMPlexSans-Medium.otf}
\newfontfamily\headingfont{IBMPlexSansCondensed-SemiBold.otf}

% No hyphenation: a keyword split across lines ("Hiber-nate") reaches an ATS
% parser as two fragments. Text is justified, so microtype's glyph expansion
% and \emergencystretch absorb the spacing hyphenation would.
\frenchspacing % single space after full stops
\hyphenpenalty=10000 \emergencystretch=1.5em
\exhyphenpenalty=10000
\setlength{\parindent}{0pt}

% ------------------------------------------------------------
%  Page-break guard. \raggedbottom-safe \needspace: breaks only when the
%  block really does not fit (needspace's own leaves a -100 penalty that
%  TeX prefers as the break, ending pages early).
% ------------------------------------------------------------
\renewcommand{\needspace}[1]{%
  \par\penalty\@M
  \begingroup
    \setlength\dimen@{#1}%
    \dimen@ii\pagegoal \advance\dimen@ii-\pagetotal
    \ifdim\dimen@>\dimen@ii \ifdim\dimen@ii>\z@ \newpage\fi\fi
  \endgroup}
\raggedbottom

% ------------------------------------------------------------
%  Building blocks
% ------------------------------------------------------------
\newcommand{\link}[2]{\href{#1}{\textcolor{accent}{#2}}}
\newcommand{\middot}{\textperiodcentered\space}
% fixed-width, centred icon box so icons and the text after them line up;
% lowered 0.5pt to sit between cap-height and x-height centres (mostly lowercase labels)
\newcommand{\iconitem}[2]{\mbox{\makebox[1.2em][c]{\raisebox{-0.5pt}{\textcolor{accent}{#1}}}\hspace{0.35em}#2}}
\newcommand{\sep}{\hspace{1.5em}}

% \profile{text}: the intro paragraph under the header
\newcommand{\profile}[1]{\par\vspace{6mm}{\fontsize{10}{14}\selectfont #1\par}}

% \cvsection[optional muted note]{Heading}
\newcommand{\cvsection}[2][]{%
  \par\addvspace{5.5mm}% max(this, the gap an \entry leaves), not the sum
  \needspace{6\baselineskip}%
  {\headingfont\fontsize{12}{14}\selectfont\color{accent}\MakeUppercase{#2}}%
  \if\relax\detokenize{#1}\relax\else
    \hspace{0.6em}{\fontsize{8.5}{10}\selectfont\color{muted}#1}%
  \fi
  \hspace{3mm}{\color{hair}\leaders\hrule height 0.62ex depth -0.53ex\hfill}\kern0pt\par
  \nobreak\vspace{2.2mm}\nobreak}

% \entry{title}{dates}{meta line}{body}
\newcommand{\entry}[4]{%
  \needspace{5\baselineskip}%
  {\bfseries\color{ink}#1}\hfill{\fontsize{9}{11}\selectfont\color{accent}#2}\par
  \if\relax\detokenize{#3}\relax\else
    {\fontsize{8.8}{11.5}\selectfont\color{muted}#3\par}%
  \fi
  \vspace{1.2mm}%
  #4%
  \par\addvspace{3.8mm}}

\setlist[itemize]{
  leftmargin=1.05em, labelsep=0.55em, itemsep=2pt, parsep=0pt, topsep=0pt,
  label={\textcolor{accent}{\rule[0.32ex]{3.3pt}{3.3pt}}},
  before={\fontsize{9.5}{13}\selectfont}}

\newcommand{\bodytext}[1]{{\fontsize{9.5}{13}\selectfont #1\par}}

% cvgrid: two-column label/text grid (skills, other experience).
% \gridrow ends a row and adds the row gap (\\[..] would be swallowed by
% multi-line cells, so the gap goes in with \noalign).
\newenvironment{cvgrid}
  {\par\begingroup\fontsize{9.5}{13}\selectfont
   \tabularx{\linewidth}{@{}>{\raggedright\bfseries\leavevmode\color{ink}}p{3.7cm}@{\hspace{4mm}}X@{}}}
  {\endtabularx\par\endgroup}
\newcommand{\gridrow}{\\\noalign{\vskip 2.2mm}}

% \languages{\lang{Español}{nativo} \lang{Inglés}{C1} ...}: one line,
% \sep between entries
\newif\ifcv@firstlang
\newcommand{\languages}[1]{\cv@firstlangtrue\bodytext{#1}}
\newcommand{\lang}[2]{%
  \ifcv@firstlang\cv@firstlangfalse\else\sep\fi
  \textbf{\color{ink}#1}~ #2}

% ------------------------------------------------------------
%  Personal data (set in personal.tex) and per-language strings
%  (set in each language file's preamble)
% ------------------------------------------------------------
\newcommand*{\cvname}[1]{\def\cv@name{#1}}
\newcommand*{\cvemail}[1]{\def\cv@email{#1}}
\newcommand*{\cvphone}[1]{\def\cv@phone{#1}}
\newcommand*{\cvweb}[2]{\def\cv@weburl{#1}\def\cv@webtext{#2}}
\newcommand*{\cvlinkedin}[2]{\def\cv@liurl{#1}\def\cv@litext{#2}}
\newcommand*{\cvgithub}[2]{\def\cv@ghurl{#1}\def\cv@ghtext{#2}}
\newcommand*{\cvphoto}[1]{\def\cv@photo{#1}}
\newcommand*{\cvjobtitle}[1]{\def\cv@jobtitle{#1}}
\newcommand*{\cvage}[1]{\def\cv@age{#1}}
\newcommand*{\cvlocation}[1]{\def\cv@location{#1}}

% ------------------------------------------------------------
%  Header
% ------------------------------------------------------------
% contact grid: 3 columns, so icons and text align vertically
\newcommand*{\cv@contact}{%
  \begin{tabular}{@{}l@{\hspace{1.4em}}l@{\hspace{1.4em}}l@{}}
  \iconitem{\faEnvelope[regular]}{\href{mailto:\cv@email}{\cv@email}} &
  \iconitem{\faPhone*}{\cv@phone} &
  \iconitem{\faGlobe}{\href{\cv@weburl}{\cv@webtext}}\\[0.6mm]
  \iconitem{\faLinkedin}{\href{\cv@liurl}{\cv@litext}} &
  \iconitem{\faGithub}{\href{\cv@ghurl}{\cv@ghtext}} &
  \end{tabular}}
\newcommand*{\cv@details}{%
  \iconitem{\faBirthdayCake}{\cv@age}\sep
  \iconitem{\faMapMarker*}{\cv@location}}

\newlength{\photosize}\setlength{\photosize}{4.5cm}
\newcommand{\makeheader}{%
  \begin{minipage}[c]{\dimexpr\linewidth-\photosize-6mm\relax}
    {\fontsize{8.8}{11}\selectfont\color{muted}\cv@contact\par}%
    \vspace{6.5mm}%
    {\namefont\fontsize{25}{28}\selectfont\color{ink}\cv@name\par}%
    \vspace{2mm}%
    {\jobtitlefont\fontsize{11}{13}\selectfont\color{accent}\MakeUppercase{\cv@jobtitle}\par}%
    \vspace{3.5mm}%
    {\fontsize{9}{11}\selectfont\color{muted}\cv@details\par}%
  \end{minipage}\hfill
  \begin{minipage}[c]{\photosize}
    \begin{tikzpicture}
      \clip[rounded corners=3mm] (0,0) rectangle (\photosize,\photosize);
      \node[anchor=south west, inner sep=0] at (0,0)
        {\includegraphics[width=\photosize]{\cv@photo}};
    \end{tikzpicture}
  \end{minipage}\par}

% ------------------------------------------------------------
%  Footer, PDF metadata, document colour
% ------------------------------------------------------------
\pagestyle{fancy}
\fancyhf{}
\renewcommand{\headrulewidth}{0pt}
\fancyfoot[R]{\fontsize{8}{10}\selectfont\color{muted}\thepage\,/\,\pageref*{LastPage}}
\fancyfoot[L]{\fontsize{8}{10}\selectfont\color{muted}\cv@name}

\hypersetup{pdfpagemode=UseNone}
\AtBeginDocument{%
  \hypersetup{pdftitle={\cv@name\space - CV}, pdfauthor={\cv@name}}%
  \color{body}}

\InputIfFileExists{personal.tex}{}
  {\ClassError{aguijos-cv}{personal.tex not found}
    {Put personal.tex (name, contact details, photo) next to the CV file.}}
