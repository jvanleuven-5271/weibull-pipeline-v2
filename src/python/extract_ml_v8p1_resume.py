#!/usr/bin/env python3
"""
extract_ml_v8p1_resume.py
Hybrid PDF extractor with resume, logging, and progress bar.
"""

import os, re, time, sys, pandas as pd, numpy as np, pdfplumber
from sentence_transformers import SentenceTransformer, util
from tqdm import tqdm

MODEL_NAME = "sentence-transformers/all-MiniLM-L6-v2"
HF_HOME = os.environ.get("HF_HOME") or os.path.expanduser("~/.cache/huggingface")
os.makedirs(HF_HOME, exist_ok=True)

regex_value = re.compile(r"\b(\d+(?:\.\d+)?)\s*(%|per\s*cent|day|days|week|weeks|month|months)?\b", re.I)
regex_ci    = re.compile(r"\(?(?:95\s*%?\s*CI[:\s]*|confidence\s*interval[:\s]*|CI[:\s]*)\s*([\d\.]+)\s*(?:,|;|to|–|-|—)\s*([\d\.]+)\)?", re.I)
regex_terms = re.compile(r"\b(prevalence|incidence|risk\s*ratio|odds\s*ratio|hazard\s*ratio|infection\s*rate|"
                         r"amputation\s*rate|healing\s*time|ulcer\s*area\s*reduction|closure\s*time|"
                         r"cure\s*rate|mortality|probability|duration|cost|utility|icer|bacterial\s*count|"
                         r"recurrence|event\s*rate|transition\s*probability|qaly)\b", re.I)

def extract_text_pages(pdf_path):
    with pdfplumber.open(pdf_path) as pdf:
        return [(i + 1, re.sub(r"\s+", " ", (page.extract_text() or ""))) for i, page in enumerate(pdf.pages)]

def find_candidates(text):
    matches = []
    for m in regex_value.finditer(text):
        a, b = m.span()
        snippet = text[max(0, a - 60): min(len(text), b + 60)]
        matches.append(dict(variable=None, value=float(m.group(1)),
                            unit=(m.group(2) or "").strip(), ci_low=np.nan, ci_high=np.nan,
                            context_snippet=snippet))
    for m in regex_ci.finditer(text):
        a, b = m.span()
        snippet = text[max(0, a - 60): min(len(text), b + 60)]
        matches.append(dict(variable="ci_range", value=np.nan, unit="",
                            ci_low=float(m.group(1)), ci_high=float(m.group(2)),
                            context_snippet=snippet))
    return matches

def semantic_linking(page_texts, model):
    results = []
    for page_num, text in page_texts:
        sentences = re.split(r"(?<=[.!?])\s+", text)
        var_sent = [s for s in sentences if regex_terms.search(s)]
        val_sent = [s for s in sentences if regex_value.search(s) or regex_ci.search(s)]
        if not var_sent or not val_sent: continue
        var_emb = model.encode(var_sent, convert_to_tensor=True)
        val_emb = model.encode(val_sent, convert_to_tensor=True)
        sim = util.cos_sim(val_emb, var_emb)
        for i, val_s in enumerate(val_sent):
            j_best = int(np.argmax(sim[i].cpu().numpy()))
            best_var = regex_terms.search(var_sent[j_best])
            variable = best_var.group(1).lower().replace(" ", "_") if best_var else None
            results.append(dict(variable=variable, context_snippet=val_s,
                                page=page_num, conf_text=float(sim[i][j_best])))
    return results

def process_pdf(pdf_path, model):
    paper_id = os.path.splitext(os.path.basename(pdf_path))[0]
    pages = extract_text_pages(pdf_path)
    sem_hits = semantic_linking(pages, model)
    rows = []
    for page_num, text in pages:
        for c in find_candidates(text):
            hits = [h for h in sem_hits if h["page"] == page_num]
            if hits:
                best = max(hits, key=lambda h: util.cos_sim(
                    model.encode(c["context_snippet"], convert_to_tensor=True),
                    model.encode(h["context_snippet"], convert_to_tensor=True)))
                c["variable"] = c.get("variable") or best.get("variable")
                c["conf_text"] = best.get("conf_text")
            c.update(dict(paper_id=paper_id, page=page_num,
                          section="Unknown", subtype=""))
            rows.append(c)
    return rows

def extract_folder(folder_path, out_csv, log_dir=None):
    os.makedirs(log_dir or ".", exist_ok=True)
    done = set()
    if os.path.exists(out_csv):
        try:
            done = set(pd.read_csv(out_csv)["paper_id"].unique())
        except Exception: pass

    pdfs = [f for f in os.listdir(folder_path) if f.lower().endswith(".pdf")]
    remaining = [f for f in pdfs if os.path.splitext(f)[0] not in done]

    print(f"📄 {len(pdfs)} total PDFs | skipping {len(pdfs)-len(remaining)} already done.")
    if not remaining: return print("✅ Nothing left to extract.")

    print(f"⏳ Loading model '{MODEL_NAME}' ...")
    t0 = time.time()
    model = SentenceTransformer(MODEL_NAME, cache_folder=HF_HOME)
    print(f"✅ Model ready in {time.time()-t0:.1f}s\n")

    all_rows = []
    for pdf_file in tqdm(remaining, desc="Extracting", ncols=80):
        path = os.path.join(folder_path, pdf_file)
        try:
            all_rows.extend(process_pdf(path, model))
        except Exception as e:
            print(f"⚠️ {pdf_file}: {e}")

    if not all_rows:
        print("⚠️ No new data extracted.")
        return

    df_new = pd.DataFrame(all_rows)
    if os.path.exists(out_csv):
        df_prev = pd.read_csv(out_csv)
        df = pd.concat([df_prev, df_new], ignore_index=True)
    else:
        df = df_new
    df.to_csv(out_csv, index=False)

    log_path = os.path.join(log_dir or ".", f"runlog_{int(time.time())}.txt")
    with open(log_path, "w") as f:
        f.write(f"{len(df_new)} new rows, {len(df)} total. Finished {time.ctime()}.\n")
    print(f"✅ Added {len(df_new)} rows → {out_csv}\n🧾 Log saved: {log_path}")
