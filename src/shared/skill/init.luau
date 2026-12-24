--!strict
-- Titik temu server dan HP untuk pertarungan skill.
return {
	-- Ruang ke-n berdiri di sini: jauh dari dunia lain, dan antar ruang cukup jauh supaya tidak saling terlihat
	ASAL = Vector3.new(0, 0, 3000),
	JARAK_RUANG = 600,
	-- isi folder saluran: Minta dan Bidik dari HP, Kabar dan Goyang dari server
	SALURAN = "SkillSaluran",
	WADAH = "SkillAset",
	STATUS = "SkillStatus",
	STATUS_ARENA = "ArenaStatus_", -- ditambah nama arenanya
}
