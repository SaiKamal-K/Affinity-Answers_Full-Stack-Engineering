-- =============================================================================
-- Rfam Database Queries
-- =============================================================================
-- Database:  Rfam (public MySQL)
-- Host:      mysql-rfam-public.ebi.ac.uk
-- Port:      4497
-- User:      rfamro
-- Password:  (none)
--
-- Connect:
--   mysql --user rfamro --host mysql-rfam-public.ebi.ac.uk --port 4497 --database Rfam
-- =============================================================================


-- -----------------------------------------------------------------------------
-- Question A
-- How many types of Acacia plants are present in the taxonomy table?
-- -----------------------------------------------------------------------------
-- The taxonomy table stores species names in the 'species' column.
-- Acacia species are identified by names starting with "Acacia ".
-- We use LIKE 'Acacia %' (with a trailing space) to match species names
-- belonging to the Acacia genus while avoiding partial matches with
-- unrelated names (e.g. a hypothetical "Acacialike" genus).

SELECT COUNT(*) AS acacia_type_count
FROM   taxonomy
WHERE  species LIKE 'Acacia %';


-- -----------------------------------------------------------------------------
-- Question B
-- Which type of wheat has the longest DNA sequence?
-- -----------------------------------------------------------------------------
-- Wheat belongs to the genus Triticum.  We join rfamseq (which carries
-- sequence length) to taxonomy (which carries species names) on ncbi_id,
-- filter for Triticum species, and return the one with the longest sequence.

SELECT   t.species   AS wheat_type,
         rs.length   AS dna_sequence_length
FROM     rfamseq  rs
JOIN     taxonomy t ON rs.ncbi_id = t.ncbi_id
WHERE    t.species LIKE 'Triticum%'
ORDER BY rs.length DESC
LIMIT    1;


-- -----------------------------------------------------------------------------
-- Question C
-- List families where the maximum DNA sequence length exceeds 1,000,000.
-- Return page 9 of results (15 results per page), sorted by max length DESC.
-- -----------------------------------------------------------------------------
-- We join three tables:
--   family       → provides rfam_acc (accession) and rfam_id (name)
--   full_region  → links families to sequences via rfam_acc and rfamseq_acc
--   rfamseq      → provides the DNA sequence length
--
-- Grouping by family and taking MAX(rs.length) gives us the longest
-- sequence associated with each family.  The HAVING clause filters out
-- families whose max length is 1,000,000 or less.
--
-- Pagination:
--   Page 1 → rows   1–15   → OFFSET   0
--   Page 9 → rows 121–135  → OFFSET 120

SELECT   f.rfam_acc  AS family_accession,
         f.rfam_id   AS family_name,
         MAX(rs.length) AS max_dna_sequence_length
FROM     family      f
JOIN     full_region fr ON f.rfam_acc  = fr.rfam_acc
JOIN     rfamseq     rs ON fr.rfamseq_acc = rs.rfamseq_acc
GROUP BY f.rfam_acc, f.rfam_id
HAVING   MAX(rs.length) > 1000000
ORDER BY max_dna_sequence_length DESC
LIMIT    15
OFFSET   120;
