import { Head, Link as InertiaLink, useForm } from "@inertiajs/react";
import Box from "@mui/material/Box";
import Button from "@mui/material/Button";
import Card from "@mui/material/Card";
import CardContent from "@mui/material/CardContent";
import MenuItem from "@mui/material/MenuItem";
import TextField from "@mui/material/TextField";
import { useState } from "react";

import MemoryForm from "./Form";

import type { FormData } from "./Form";
import type { SyntheticEvent } from "react";

import PageHeader from "@/admin/components/PageHeader";
import AdminLayout from "@/admin/layouts/AdminLayout";

interface CreateFormData extends FormData {
    user_id: string;
    visitor_email: string;
}

interface UserOption {
    id: string;
    name: string;
    email: string;
}

type IdentityType = "user" | "visitor";

export default function Create({ users }: { users: UserOption[] }) {
    const [identityType, setIdentityType] = useState<IdentityType>("user");
    const form = useForm<CreateFormData>({
        feature: "targeted-resume",
        category: "preference",
        user_id: "",
        visitor_email: "",
        key: "",
        content: "",
        confidence: 50,
        is_active: true,
    });

    // A memory belongs to one identity, so the one not chosen is emptied.
    const changeIdentityType = (type: IdentityType) => {
        setIdentityType(type);
        form.setData({ ...form.data, user_id: "", visitor_email: "" });
        form.clearErrors("user_id", "visitor_email");
    };

    const handleSubmit = (e: SyntheticEvent<HTMLFormElement>) => {
        e.preventDefault();
        form.post("/admin/ai/memories");
    };

    return (
        <AdminLayout>
            <Head title="New | Memories" />
            <PageHeader
                title="Add Memory Entry"
                backHref="/admin/ai/memories"
                backLabel="Back to AI Memories"
            />

            <Card>
                <CardContent>
                    <Box component="form" onSubmit={handleSubmit}>
                        <Box
                            sx={{
                                display: "grid",
                                gap: 2,
                                gridTemplateColumns: {
                                    xs: "1fr",
                                    md: "1fr 1fr",
                                },
                                mb: 2,
                            }}
                        >
                            <TextField
                                label="Belongs to"
                                select
                                required
                                size="small"
                                value={identityType}
                                onChange={(e) => {
                                    changeIdentityType(
                                        e.target.value as IdentityType,
                                    );
                                }}
                            >
                                <MenuItem value="user">A user</MenuItem>
                                <MenuItem value="visitor">
                                    A visitor, by email
                                </MenuItem>
                            </TextField>

                            {identityType === "user" ? (
                                <TextField
                                    key="user_id"
                                    label="User"
                                    select
                                    required
                                    size="small"
                                    value={form.data.user_id}
                                    onChange={(e) => {
                                        form.setData("user_id", e.target.value);
                                    }}
                                    error={!!form.errors.user_id}
                                    helperText={form.errors.user_id}
                                >
                                    {users.map((user) => (
                                        <MenuItem key={user.id} value={user.id}>
                                            {user.name} ({user.email})
                                        </MenuItem>
                                    ))}
                                </TextField>
                            ) : (
                                <TextField
                                    key="visitor_email"
                                    label="Visitor email"
                                    type="email"
                                    required
                                    size="small"
                                    value={form.data.visitor_email}
                                    onChange={(e) => {
                                        form.setData(
                                            "visitor_email",
                                            e.target.value,
                                        );
                                    }}
                                    error={!!form.errors.visitor_email}
                                    helperText={form.errors.visitor_email}
                                />
                            )}
                        </Box>

                        <MemoryForm
                            data={form.data}
                            setData={form.setData}
                            errors={form.errors}
                        />

                        <Box
                            sx={{
                                display: "flex",
                                justifyContent: "flex-end",
                                gap: 2,
                                mt: 3,
                            }}
                        >
                            <Button
                                component={InertiaLink}
                                href="/admin/ai/memories"
                                color="inherit"
                            >
                                Cancel
                            </Button>
                            <Button
                                type="submit"
                                variant="contained"
                                disabled={form.processing}
                            >
                                Create Memory
                            </Button>
                        </Box>
                    </Box>
                </CardContent>
            </Card>
        </AdminLayout>
    );
}
